FROM fedora:latest

RUN dnf -y install --setopt=install_weak_deps=False \
      novnc \
      python3 \
      python3-pip \
      python3-tkinter \
      python3-websockify \
      tini \
      x11vnc \
      xorg-x11-server-Xvfb && \
    dnf clean all && \
    rm -rf /var/cache/dnf

WORKDIR /app

COPY requirements.txt /app/requirements.txt
COPY demo_gui.py /app/demo_gui.py
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh && \
    if [ -s /app/requirements.txt ]; then \
      pip3 install --no-cache-dir -r /app/requirements.txt; \
    fi

ENV DISPLAY=:1 \
    VNC_PORT=5900 \
    NOVNC_PORT=6080 \
    VNC_PASSWORD=containergui \
    SCREEN_WIDTH=1280 \
    SCREEN_HEIGHT=800 \
    SCREEN_DEPTH=24

EXPOSE 5900 6080

# tini runs as PID 1: it passes the stop signal to the app and cleans up finished processes.
# The entrypoint is outside /app so that mounting a project over /app does not hide it.
ENTRYPOINT ["tini", "--", "/usr/local/bin/entrypoint.sh"]
