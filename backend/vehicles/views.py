from rest_framework import viewsets, status
from rest_framework.decorators import action, api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.http import HttpResponse
from django.utils import timezone
from .models import Vehicle, GpsTracker
from .serializers import VehicleSerializer, GpsTrackerSerializer

from reportlab.lib.pagesizes import A4  
from reportlab.lib import colors
from reportlab.lib.units import mm
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table,
    TableStyle, HRFlowable 
)
from reportlab.graphics.shapes import Drawing, Rect, String
import io


# ── ORANGE TransitTrack ──────────────────────────────────
ORANGE     = colors.HexColor("#FF6B00")
ORANGE_LT  = colors.HexColor("#FFF3E0")
WHITE      = colors.white
DARK       = colors.HexColor("#1A1A1A")
GRAY       = colors.HexColor("#888888")
GRAY_LT    = colors.HexColor("#F5F5F5")
GREEN      = colors.HexColor("#2E7D32")
GREEN_LT   = colors.HexColor("#E8F5E9")
RED_LT     = colors.HexColor("#FFEEEE")


class VehicleViewSet(viewsets.ModelViewSet):
    queryset         = Vehicle.objects.all().order_by("-created_at")
    serializer_class = VehicleSerializer

    def destroy(self, request, *args, **kwargs):
        vehicle = self.get_object()
        immat   = vehicle.immatriculation
        vehicle.delete()
        return Response(
            {"message": f"{immat} supprimé avec succès"},
            status=status.HTTP_204_NO_CONTENT
        )

    @action(detail=True, methods=["get"],
            url_path="last-position")
    def last_position(self, request, pk=None):
        vehicle = self.get_object()
        try:
            pos = vehicle.tracker.positions.first()
            if pos:
                from positions.serializers import GpsPositionSerializer
                return Response(GpsPositionSerializer(pos).data)
            return Response({"message": "Pas de position"},
                            status=404)
        except Exception:
            return Response({"message": "Pas de tracker"},
                            status=404)

    @action(detail=True, methods=["get"], url_path="history")
    def history(self, request, pk=None):
        vehicle = self.get_object()
        limit   = int(request.query_params.get("limit", 50))
        try:
            from positions.serializers import GpsPositionSerializer
            positions = vehicle.tracker.positions.all()[:limit]
            return Response(
                GpsPositionSerializer(positions, many=True).data)
        except Exception:
            return Response([], status=200)


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def export_pdf(request):
    """Génère un rapport PDF professionnel de la flotte"""

    vehicles = Vehicle.objects.all().prefetch_related(
        'tracker__positions')

    # Préparer les données
    vehicles_data = []
    total_positions = 0
    for v in vehicles:
        last_pos  = None
        nb_pos    = 0
        is_online = False
        try:
            last_pos  = v.tracker.positions.first()
            nb_pos    = v.tracker.positions.count()
            is_online = v.tracker.is_online
        except Exception:
            pass
        total_positions += nb_pos
        vehicles_data.append({
            'v':        v,
            'last_pos': last_pos,
            'nb_pos':   nb_pos,
            'online':   is_online,
        })

    online_count  = sum(1 for d in vehicles_data if d['online'])
    offline_count = len(vehicles_data) - online_count

    # ── Construire le PDF ────────────────────────────────
    buffer = io.BytesIO()
    W, H   = A4
    doc    = SimpleDocTemplate(
        buffer, pagesize=A4,
        leftMargin=18*mm, rightMargin=18*mm,
        topMargin=18*mm, bottomMargin=18*mm
    )
    CONTENT_W = W - 36*mm

    def sp(h=6):
        return Spacer(1, h*mm)

    story = []

    # ── Header orange ────────────────────────────────────
    header = Drawing(CONTENT_W, 70)
    header.add(Rect(0, 0, CONTENT_W, 70,
                    fillColor=ORANGE, strokeColor=None, rx=10))
    header.add(String(16, 48,
        "TransitTrack",
        fontSize=22, fillColor=WHITE,
        fontName='Helvetica-Bold'))
    header.add(String(16, 30,
        "Rapport de flotte — HATECH Djibouti",
        fontSize=12, fillColor=colors.HexColor("#FFD0A0"),
        fontName='Helvetica'))
    header.add(String(16, 14,
        f"Généré le {timezone.now().strftime('%d/%m/%Y à %H:%M')} "
        f"par {request.user.username}",
        fontSize=10, fillColor=colors.HexColor("#FFD0A0"),
        fontName='Helvetica'))
    story.append(header)
    story.append(sp(4))

    # ── Stats ─────────────────────────────────────────────
    stats_data = [[
        _stat_cell(str(len(vehicles_data)),
                   "Total Véhicules", ORANGE),
        _stat_cell(str(online_count),
                   "En ligne", GREEN),
        _stat_cell(str(offline_count),
                   "Hors ligne", GRAY),
        _stat_cell(str(total_positions),
                   "Positions GPS", ORANGE),
    ]]
    stats_table = Table(stats_data,
        colWidths=[CONTENT_W/4]*4)
    stats_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), GRAY_LT),
        ('ROUNDEDCORNERS', [8]),
        ('TOPPADDING',    (0,0), (-1,-1), 6),
        ('BOTTOMPADDING', (0,0), (-1,-1), 6),
    ]))
    story.append(stats_table)
    story.append(sp(6))

    # ── Titre section ─────────────────────────────────────
    story.append(Paragraph(
        "Liste des véhicules",
        ParagraphStyle('h2',
            fontSize=14, fontName='Helvetica-Bold',
            textColor=DARK, spaceAfter=8,
            borderPadding=(0, 0, 4, 0))
    ))
    story.append(HRFlowable(
        width="100%", thickness=2,
        color=ORANGE, spaceAfter=10))

    # ── Tableau véhicules ─────────────────────────────────
    th = ParagraphStyle('th',
        fontSize=10, fontName='Helvetica-Bold',
        textColor=WHITE, alignment=TA_CENTER)
    td = ParagraphStyle('td',
        fontSize=9,  fontName='Helvetica',
        textColor=DARK)
    td_c = ParagraphStyle('tdc',
        fontSize=9, fontName='Helvetica',
        textColor=DARK, alignment=TA_CENTER)

    headers = [
        Paragraph("Immatriculation", th),
        Paragraph("Marque / Modèle", th),
        Paragraph("Chauffeur", th),
        Paragraph("Statut", th),
        Paragraph("Positions GPS", th),
        Paragraph("Dernière vitesse", th),
    ]

    rows = [headers]
    for d in vehicles_data:
        v       = d['v']
        online  = d['online']
        last    = d['last_pos']
        nb      = d['nb_pos']

        status_text = "En ligne" if online else "Hors ligne"
        status_color = GREEN if online else GRAY

        speed_text = (
            f"{last.speed:.0f} km/h"
            if last else "—"
        )

        rows.append([
            Paragraph(f"<b>{v.immatriculation}</b>", td),
            Paragraph(f"{v.marque} {v.modele}", td),
            Paragraph(v.chauffeur or "Non assigné", td),
            Paragraph(status_text, ParagraphStyle(
                'st', fontSize=9,
                fontName='Helvetica-Bold',
                textColor=status_color,
                alignment=TA_CENTER)),
            Paragraph(str(nb), td_c),
            Paragraph(speed_text, td_c),
        ])

    col_w = [
        CONTENT_W*0.18,
        CONTENT_W*0.22,
        CONTENT_W*0.20,
        CONTENT_W*0.15,
        CONTENT_W*0.12,
        CONTENT_W*0.13,
    ]
    tbl = Table(rows, colWidths=col_w,
                repeatRows=1)

    tbl_style = [
        # Header
        ('BACKGROUND',    (0,0), (-1,0),  ORANGE),
        ('TEXTCOLOR',     (0,0), (-1,0),  WHITE),
        ('TOPPADDING',    (0,0), (-1,-1), 8),
        ('BOTTOMPADDING', (0,0), (-1,-1), 8),
        ('LEFTPADDING',   (0,0), (-1,-1), 8),
        ('RIGHTPADDING',  (0,0), (-1,-1), 8),
        ('GRID',          (0,0), (-1,-1), 0.5,
         colors.HexColor("#E0E0E0")),
        ('VALIGN',        (0,0), (-1,-1), 'MIDDLE'),
    ]
    # Lignes alternées
    for i in range(1, len(rows)):
        if i % 2 == 0:
            tbl_style.append(
                ('BACKGROUND', (0,i), (-1,i), ORANGE_LT))
        else:
            tbl_style.append(
                ('BACKGROUND', (0,i), (-1,i), WHITE))

    tbl.setStyle(TableStyle(tbl_style))
    story.append(tbl)
    story.append(sp(8))

    # ── Détail par véhicule ───────────────────────────────
    if vehicles_data:
        story.append(Paragraph(
            "Détail par véhicule",
            ParagraphStyle('h2',
                fontSize=14, fontName='Helvetica-Bold',
                textColor=DARK, spaceAfter=8)
        ))
        story.append(HRFlowable(
            width="100%", thickness=2,
            color=ORANGE, spaceAfter=10))

        for d in vehicles_data:
            v      = d['v']
            last   = d['last_pos']
            online = d['online']

            detail_data = [
                [
                    _detail_cell("Immatriculation",
                                 v.immatriculation),
                    _detail_cell("Marque",
                                 v.marque),
                    _detail_cell("Modèle",
                                 v.modele),
                ],
                [
                    _detail_cell("Chauffeur",
                        v.chauffeur or "Non assigné"),
                    _detail_cell("Statut",
                        "En ligne" if online
                        else "Hors ligne"),
                    _detail_cell("Positions GPS",
                        str(d['nb_pos'])),
                ],
            ]

            if last:
                detail_data.append([
                    _detail_cell("Latitude",
                        f"{last.latitude:.6f}"),
                    _detail_cell("Longitude",
                        f"{last.longitude:.6f}"),
                    _detail_cell("Dernière vitesse",
                        f"{last.speed:.0f} km/h"),
                ])

            detail_tbl = Table(
                detail_data,
                colWidths=[CONTENT_W/3]*3)
            detail_tbl.setStyle(TableStyle([
                ('BACKGROUND', (0,0), (-1,-1), GRAY_LT),
                ('TOPPADDING',    (0,0), (-1,-1), 8),
                ('BOTTOMPADDING', (0,0), (-1,-1), 8),
                ('LEFTPADDING',   (0,0), (-1,-1), 10),
                ('GRID', (0,0), (-1,-1), 0.5,
                 colors.HexColor("#E0E0E0")),
            ]))

            # Titre du véhicule
            story.append(Paragraph(
                f"🚛  {v.immatriculation} — "
                f"{v.marque} {v.modele}",
                ParagraphStyle('vh',
                    fontSize=11,
                    fontName='Helvetica-Bold',
                    textColor=ORANGE,
                    spaceAfter=6)
            ))
            story.append(detail_tbl)
            story.append(sp(4))

    # ── Footer ────────────────────────────────────────────
    story.append(sp(4))
    footer_draw = Drawing(CONTENT_W, 24)
    footer_draw.add(Rect(
        0, 0, CONTENT_W, 24,
        fillColor=ORANGE_LT,
        strokeColor=ORANGE,
        strokeWidth=0.5, rx=6))
    footer_draw.add(String(10, 8,
        "TransitTrack — HATECH Djibouti 2026 — "
        "Rapport généré automatiquement",
        fontSize=9,
        fillColor=colors.HexColor("#854F0B"),
        fontName='Helvetica'))
    story.append(footer_draw)

    # ── Générer ───────────────────────────────────────────
    doc.build(story)
    pdf = buffer.getvalue()
    buffer.close()

    response = HttpResponse(pdf,
        content_type='application/pdf')
    response['Content-Disposition'] = (
        'attachment; '
        'filename="rapport_transittrack.pdf"')
    return response


def _stat_cell(value, label, color):
    """Cellule stat pour le PDF"""
    return Paragraph(
        f'<font size="22" color="{color.hexval()}">'
        f'<b>{value}</b></font><br/>'
        f'<font size="9" color="#888888">{label}</font>',
        ParagraphStyle('sc',
            alignment=TA_CENTER,
            leading=26)
    )


def _detail_cell(label, value):
    """Cellule détail pour le PDF"""
    return Paragraph(
        f'<font size="9" color="#888888">{label}</font><br/>'
        f'<font size="11"><b>{value}</b></font>',
        ParagraphStyle('dc', leading=16)
    )