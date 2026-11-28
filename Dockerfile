FROM node:16-bullseye

# adb para o container falar com o celular (via Wi-Fi: adb connect IP:5555)
RUN apt-get update \
 && apt-get install -y --no-install-recommends android-tools-adb \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY . .

# instala deps (node-pty compila bem no Linux/Node 16), gera o dist e instala as deps de runtime
RUN npm install \
 && npm run dist \
 && cd dist \
 && npm install --production

EXPOSE 8000
WORKDIR /app/dist

# conecta no celular (IP vem por -e PHONE=...) e sobe o servidor web
CMD sh -c "adb start-server >/dev/null 2>&1; adb connect ${PHONE:-10.0.0.159:5555}; node index.js"
