FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install components
RUN apt-get update && apt-get install -y \
    tigervnc-standalone-server \
    tigervnc-common \
    xfce4 \
    xfce4-terminal \
    chocolate-doom \
    freedoom \
    novnc \
    python3-websockify \
    && rm -rf /var/lib/apt/lists/*

# VNC setup
RUN mkdir -p /root/.vnc && \
    echo "doom123" | vncpasswd -f > /root/.vnc/passwd && \
    chmod 600 /root/.vnc/passwd && \
    echo "geometry=1280x720" >> /root/.vnc/config && \
    echo "depth=24" >> /root/.vnc/config

# Add /usr/games to PATH and launch
RUN echo '#!/bin/bash\n\
export PATH=$PATH:/usr/games\n\
vncserver :0 -geometry 1280x720 -depth 24 -localhost no\n\
sleep 3\n\
websockify --web=/usr/share/novnc 6080 localhost:5900 &\n\
sleep 2\n\
export DISPLAY=:0\n\
freedoom2 &\n\
tail -f /dev/null' > /start.sh && chmod +x /start.sh

EXPOSE 5900 6080


CMD ["/start.sh"]