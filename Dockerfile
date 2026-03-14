FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Instalar dependências de sistema, gráficas e noVNC
RUN apt-get update && apt-get install -y \
    build-essential curl libpam0g-dev pamtester pkg-config libssl-dev \
    libgtk-3-dev webkit2gtk-4.0 firefox zenity \
    xvfb x11vnc fluxbox novnc websockify \
    && rm -rf /var/lib/apt/lists/*

# Setup do Rust
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
ENV PATH="/root/.cargo/bin:${PATH}"

WORKDIR /app
COPY . .

# Build do BrasilID
RUN cargo build --release && \
    cp target/release/liblibpam_brid.so /lib/x86_64-linux-gnu/security/pam_brid.so && \
    cp target/release/brid-helper /usr/local/bin/brid-helper

# Configuração do PAM e Usuário
RUN useradd -m testuser && echo "testuser:password" | chpasswd && \
    echo "auth required pam_brid.so" > /etc/pam.d/brid-test

# Script de inicialização do ambiente gráfico
# Substitua a parte do entrypoint.sh no seu Dockerfile:
RUN echo '#!/bin/bash\n\
# 1. Iniciar o X virtual\n\
Xvfb :1 -screen 0 1280x1024x24 &\n\
export DISPLAY=:1\n\
sleep 2\n\
\n\
# 2. Iniciar o gerenciador de janelas e o servidor VNC\n\
fluxbox &\n\
x11vnc -display :1 -nopw -forever -quiet &\n\
sleep 2\n\
\n\
# 3. Iniciar o Proxy Web (noVNC)\n\
# No Ubuntu 24.04, o comando é novnc_proxy\n\
/usr/bin/novnc_proxy --vnc localhost:5900 --listen 6080 &\n\
\n\
echo "BrasilID: Interface grafica pronta em http://localhost:6080/vnc.html"\n\
/bin/bash' > /app/entrypoint.sh && chmod +x /app/entrypoint.sh

EXPOSE 6080
ENTRYPOINT ["/app/entrypoint.sh"]