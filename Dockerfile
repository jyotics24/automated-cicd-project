
# Use a lightweight Python image as the application base.
FROM python:3.14-slim

# Set the working directory inside the Docker container.
WORKDIR /app

# Copy dependency definitions before application code.
# This allows Docker to reuse the dependency installation layer.
COPY requirements.txt .

# Install application and testing dependencies.
RUN pip install --no-cache-dir -r requirements.txt

# Copy the Flask application into the container.
COPY app/ ./app/

# Document the port used by the Flask application.
EXPOSE 5000

# Start the Flask application when the container launches.
CMD ["python", "app/app.py"]

