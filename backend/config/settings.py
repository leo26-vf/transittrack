from pathlib import Path
from datetime import timedelta
import os
from dotenv import load_dotenv

load_dotenv()

BASE_DIR = Path(__file__).resolve().parent.parent

SECRET_KEY = 'django-insecure-tintur(n$u6ip%51dskj9j3ljern80vb)gqlmed^%==!)-#ijq'

DEBUG = True

ALLOWED_HOSTS = ["*"]

INSTALLED_APPS = [
    "jazzmin",
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "rest_framework",
    "rest_framework_simplejwt",
    "corsheaders",
    "channels",
    "users",
    "vehicles",
    "positions",
]

MIDDLEWARE = [
    "corsheaders.middleware.CorsMiddleware",   # ← DOIT être en premier
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.debug",
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "config.wsgi.application"

# ── Django Channels (WebSocket GPS live) ──────────────────
ASGI_APPLICATION = "config.asgi.application"
CHANNEL_LAYERS = {
    "default": {
        "BACKEND": "channels.layers.InMemoryChannelLayer"
    }
}

# ── Base de données ────────────────────────────────────────
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / "db.sqlite3",
    }
}

# ── JWT ───────────────────────────────────────────────────
REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": (
        "rest_framework_simplejwt.authentication.JWTAuthentication",
    ),
    "DEFAULT_PERMISSION_CLASSES": (
        "rest_framework.permissions.IsAuthenticated",
    ),
}

SIMPLE_JWT = {
    "ACCESS_TOKEN_LIFETIME":  timedelta(minutes=60),
    "REFRESH_TOKEN_LIFETIME": timedelta(days=7),
    "AUTH_HEADER_TYPES": ("Bearer",),
}

# ── CORS (Flutter peut appeler l'API) ─────────────────────
CORS_ALLOW_ALL_ORIGINS = True
CORS_ALLOWED_ORIGINS = [
    "http://localhost:52276",
    "http://localhost:5173",
    "http://127.0.0.1:8000",
]

# ── Validation mots de passe ──────────────────────────────
AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator"},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

LANGUAGE_CODE = "fr-fr"
TIME_ZONE     = "Africa/Djibouti"
USE_I18N      = True
USE_TZ        = True

STATIC_URL = "/static/"
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

# ── JAZZMIN — Interface Admin Moderne ─────────────────────
JAZZMIN_SETTINGS = {
    # Titre
    "site_title":     "TransitTrack",
    "site_header":    "TransitTrack",
    "site_brand":     "TransitTrack",
    "welcome_sign":   "Bienvenue sur TransitTrack GPS",
    "copyright":      "HATECH Djibouti 2026",

    # Icône du site
    "site_icon":      None,
    "site_logo":      None,

    # Liens rapides en haut
    "topmenu_links": [
        {"name": "Dashboard",  "url": "admin:index"},
        {"name": "Véhicules",  "url": "admin:vehicles_vehicle_changelist"},
        {"name": "Positions",  "url": "admin:positions_gpsposition_changelist"},
        {"name": "API",        "url": "/api/vehicles/", "new_window": True},
    ],

    # Menu latéral
    "show_sidebar":          True,
    "navigation_expanded":   True,
    "hide_apps":             [],
    "hide_models":           [],

    # Icônes des modèles
    "icons": {
        "auth":                      "fas fa-users-cog",
        "auth.user":                 "fas fa-user",
        "auth.Group":                "fas fa-users",
        "vehicles.Vehicle":          "fas fa-truck",
        "vehicles.GpsTracker":       "fas fa-satellite",
        "positions.GpsPosition":     "fas fa-map-marker-alt",
    },

    "default_icon_parents": "fas fa-folder",
    "default_icon_children": "fas fa-circle",

    # Interface
    "related_modal_active":  True,
    "custom_css":            None,
    "custom_js":             None,
    "use_google_fonts_cdn":  True,
    "show_ui_builder":       True,
    "changeform_format":     "horizontal_tabs",
}

JAZZMIN_UI_TWEAKS = {
    "navbar_small_text":     False,
    "footer_small_text":     False,
    "body_small_text":       False,
    "brand_small_text":      False,
    "brand_colour":          "navbar-primary",
    "accent":                "accent-primary",
    "navbar":                "navbar-dark",
    "no_navbar_border":      False,
    "navbar_fixed":          True,
    "layout_boxed":          False,
    "footer_fixed":          False,
    "sidebar_fixed":         True,
    "sidebar":               "sidebar-dark-primary",
    "sidebar_nav_small_text": False,
    "sidebar_disable_expand": False,
    "sidebar_nav_child_indent": True,
    "sidebar_nav_compact_style": False,
    "sidebar_nav_legacy_style": False,
    "sidebar_nav_flat_style": False,
    "theme":                 "darkly",
    "dark_mode_theme":       "darkly",
    "button_classes": {
        "primary":   "btn-primary",
        "secondary": "btn-secondary",
        "info":      "btn-info",
        "warning":   "btn-warning",
        "danger":    "btn-danger",
        "success":   "btn-success",
    },
}