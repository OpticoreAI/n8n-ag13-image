FROM mwader/static-ffmpeg:9.0.1@sha256:54e55b0cb8f672870fc38ceb2e6c411855cb3b39c505f5f3b2505ee01ed5f2b7 AS ffmpeg

# n8n 3.6.8 uses an Alpine 3.24 runtime without apk or GraphicsMagick.
# Keep the media dependencies private; never replace the base's system libraries.
FROM alpine:3.24 AS gm-libs
RUN apk add --no-cache \
    libjpeg-turbo libpng libwebp tiff freetype libltdl libgcc libstdc++ \
    libgomp zlib bzip2 zstd \
    && mkdir -p /gm-deps \
    && cp -a /usr/lib/*.so* /gm-deps/

FROM gm-libs AS gm-build
RUN apk add --no-cache build-base curl ca-certificates xz pkgconf libtool \
    libjpeg-turbo-dev libpng-dev libwebp-dev tiff-dev freetype-dev zlib-dev bzip2-dev
WORKDIR /tmp/gm-build
# Official release announcement: https://sourceforge.net/p/graphicsmagick/mailman/message/59442503/
RUN curl --fail --location --retry 3 --proto '=https' \
    https://downloads.sourceforge.net/project/graphicsmagick/graphicsmagick/1.3.50/GraphicsMagick-1.3.50.tar.xz \
    -o GraphicsMagick-1.3.50.tar.xz \
    && echo '86d0e17c428ca8fbd7a313879831a2d3cd8f62ff436ab906fdec0b9b83a13d8f  GraphicsMagick-1.3.50.tar.xz' | sha256sum -c - \
    && tar -xJf GraphicsMagick-1.3.50.tar.xz
RUN cd GraphicsMagick-1.3.50 \
    && ./configure --prefix=/opt/graphicsmagick --enable-shared --disable-static \
       --with-modules --with-quantum-depth=16 --without-x --without-gs \
       --without-wmf --without-xml --without-perl --without-magick-plus-plus \
    && make -j4 \
    && make install \
    && test -d /opt/graphicsmagick/lib/GraphicsMagick-1.3.50/modules-Q16/coders \
    && for coder in msl mvg pcd svg url; do \
         rm -f /opt/graphicsmagick/lib/GraphicsMagick-1.3.50/modules-Q16/coders/$coder.la \
               /opt/graphicsmagick/lib/GraphicsMagick-1.3.50/modules-Q16/coders/$coder.so; \
       done \
    && test -z "$(find /opt/graphicsmagick/lib -path '*/coders/*' \
       \( -name 'msl.*' -o -name 'mvg.*' -o -name 'pcd.*' -o -name 'svg.*' -o -name 'url.*' \) -print -quit)"

FROM n8nio/n8n:3.6.8@sha256:e58f2e66fe8f22ddc13445a3eb7bdbb9417e68fb24565fd680b1db87767ede04

USER root
COPY --from=gm-build /opt/graphicsmagick/ /opt/graphicsmagick/
COPY --from=gm-libs /gm-deps/ /opt/graphicsmagick/lib/deps/
COPY --from=ffmpeg /ffprobe /usr/local/bin/ffprobe
COPY --from=ffmpeg /ffmpeg /usr/local/bin/ffmpeg
RUN printf '%s\n' '#!/bin/sh' \
    'export LD_LIBRARY_PATH=/opt/graphicsmagick/lib:/opt/graphicsmagick/lib/deps' \
    'export MAGICK_CODER_STABILITY=PRIMARY' \
    'exec /opt/graphicsmagick/bin/gm "$@"' > /usr/local/bin/gm \
    && chmod 0755 /usr/local/bin/gm /usr/local/bin/ffprobe /usr/local/bin/ffmpeg
USER node
