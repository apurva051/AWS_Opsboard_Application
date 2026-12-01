import logging

from flask import Flask, request, jsonify
from groq import APIError

from log_analyzer import analyze_logs

logging.basicConfig(level=logging.INFO)

app = Flask(__name__)


@app.get("/health")
def health():

    return jsonify({
        "status": "ok",
        "service": "ai-incident-analyzer"
    })


@app.post("/analyze")
def analyze_incident():

    body = request.get_json(silent=True) or {}

    logs = body.get("logs")
    service = body.get("service", "unknown")

    if not isinstance(logs, str) or not logs.strip():
        return jsonify({
            "error": "Application logs are required"
        }), 400

    if len(logs) > 20000:
        return jsonify({
            "error": "Logs exceed the 20000-character limit"
        }), 413

    try:

        analysis = analyze_logs(logs, service)

        return jsonify({
            "service": service,
            "status": "analysis_completed",
            "analysis": analysis
        }), 200

    except APIError:
        app.logger.exception("AI API request failed")

        return jsonify({
            "error": "AI analysis provider request failed"
        }), 502

    except Exception:
        app.logger.exception("Incident analysis failed")

        return jsonify({
            "error": "Incident analysis failed"
        }), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)