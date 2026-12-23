"""Shop API: a tiny service used to demonstrate a release pipeline."""
import os

from flask import Flask, jsonify

app = Flask(__name__)

ENV = os.getenv("APP_ENV", "local")
VERSION = os.getenv("APP_VERSION", "dev")
COLORS = {"staging": "#d97706", "production": "#15803d"}


def order_total(price, quantity):
    """Orders of 10 or more items get a 10% discount."""
    total = price * quantity
    return round(total * 0.9, 2) if quantity >= 10 else total


@app.get("/")
def home():
    color = COLORS.get(ENV, "#475569")
    return (
        f"<body style='background:{color};color:white;font-family:sans-serif;"
        f"text-align:center;padding-top:20vh'>"
        f"<h1>Shop API: {ENV.upper()}</h1><h2>Version {VERSION}</h2></body>"
    )


@app.get("/health")
def health():
    return jsonify(status="ok", env=ENV, version=VERSION)


@app.get("/total/<int:price>/<int:quantity>")
def total(price, quantity):
    return jsonify(total=order_total(price, quantity))
