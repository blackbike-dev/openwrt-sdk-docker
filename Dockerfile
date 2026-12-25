FROM debian:bookworm-slim

#https://downloads.openwrt.org/releases/25.12.6/targets/ipq806x/generic/
# https://downloads.openwrt.org/releases/25.12.6/targets/ipq806x/generic/openwrt-sdk-25.12.6-ipq806x-generic_gcc-14.3.0_musl_eabi.Linux-x86_64.tar.zst

ARG FILE_HOST=downloads.openwrt.org
ARG VERSION_PATH=releases/25.12.6/targets
ARG TARGET=ipq806x/generic

ENV GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'
WORKDIR /workdir

RUN apt-get update && apt-get install --no-install-recommends --no-install-suggests --yes \
    'build-essential' \
    'ca-certificates' \
    'clang' \
    'curl' \
    'flex' \
    'bison' \
    'g++' \
    'gawk' \
    'gcc-multilib' \
    'gettext' \
    'git' \
    'libncurses5-dev' \
    'libssl-dev' \
    'nano' \
    'python3-setuptools' \
    'quilt' \
    'rsync' \
    'swig' \
    'sudo' \
    'time' \
    'unzip' \
    'zlib1g-dev' \
    'file' \
    'wget' \
    'zstd' \
  && \
  rm -f -r '/var/lib/apt/' && \
  rm -f -r '/var/cache/apt/'

# Create a non-root user matching your host UID/GID (usually 1000)
RUN useradd -m -u 1000 -s /bin/bash builder
RUN usermod -aG sudo builder
USER builder
WORKDIR /home/builder/openwrt
# Download and extract the SDK archive dynamically based on build args
RUN SDK_URL="https://${FILE_HOST}/${VERSION_PATH}/${TARGET}/" && \
    SDK_FILE=$(curl -sL "$SDK_URL" | grep -oE 'openwrt-sdk-[^"]+\.tar\.(xz|zst)' | head -n 1) && \
    echo "${SDK_URL}${SDK_FILE}" && \
    curl -sL "${SDK_URL}${SDK_FILE}" -o sdk.tar.zst && \
    tar --zstd -xvf sdk.tar.zst --strip-components=1 && \
    rm sdk.tar.zst

RUN   cp feeds.conf.default feeds.conf.default.orig
COPY  --chown=builder:builder feeds.conf.default feeds.conf.default
COPY  --chown=builder:builder config.buildinfo .config

RUN ./scripts/feeds update -a && ./scripts/feeds install -a

WORKDIR /home/builder
COPY  --chown=builder:builder  .bash_aliases .bash_aliases
CMD ["/bin/bash"]

