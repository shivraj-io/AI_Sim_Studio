FROM node:22-bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-pip ffmpeg ca-certificates \
  libnss3 libnspr4 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 libxkbcommon0 \
  libxcomposite1 libxdamage1 libxfixes3 libxrandr2 libgbm1 libasound2 libpango-1.0-0 \
  libcairo2 libdbus-1-3 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Studio_UI/package*.json Studio_UI/
RUN cd Studio_UI && npm ci
COPY Simulation_Engine/package*.json Simulation_Engine/
RUN cd Simulation_Engine && npm ci && npx remotion browser ensure
COPY Studio_Backend/requirements.txt Studio_Backend/
RUN python3 -m pip install --break-system-packages --no-cache-dir -r Studio_Backend/requirements.txt faster-whisper numpy pydantic
COPY . .
RUN cd Studio_UI && npm run build
EXPOSE 8000
CMD ["python3","-m","uvicorn","Studio_Backend.app.main:app","--host","0.0.0.0","--port","8000"]
