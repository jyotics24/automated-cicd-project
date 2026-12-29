
from flask import Flask, jsonify
from datetime import datetime, timezone

# Initialize the Flask application.
app = Flask(__name__)


# Health-check endpoint used by Jenkins to verify deployment.
@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "healthy",
        "timestamp": datetime.now(timezone.utc).isoformat()
    }), 200


# Home endpoint to confirm that the application is running.
@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "message": "Automated CI/CD Pipeline Application",
        "status": "running"
    }), 200


# Start the Flask server on all network interfaces using port 5000.
# This allows Docker and external health checks to access the application.
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
