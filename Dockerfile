FROM mwader/static-ffmpeg:9.0.1 AS ffmpeg

FROM n8nio/n8n:2.46.6

USER root
COPY --from=ffmpeg /ffprobe /usr/local/bin/ffprobe
COPY --from=ffmpeg /ffmpeg /usr/local/bin/ffmpeg
RUN chmod 0755 /usr/local/bin/ffprobe /usr/local/bin/ffmpeg
USER node
