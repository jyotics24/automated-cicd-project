
from flask import Flask, jsonify, render_template
from datetime import datetime, timezone

# Initialize the Flask application.
app = Flask(__name__)


# Display the website homepage.
@app.route("/")
def home():
    return render_template("index.html")


# Health endpoint used by Jenkins.
@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "healthy",
        "timestamp": datetime.now(timezone.utc).isoformat()
    }), 200


# Start Flask on all network interfaces.
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
