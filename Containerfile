FROM docker.io/library/golang:1.27-trixie AS build
WORKDIR /src
RUN git clone https://github.com/amnezia-vpn/amneziawg-tools tools && cd tools && \
    git checkout ee0f0a9aa34ff0a0da4b3433b9512781cfe02843 && make -C src && cp src/wg /usr/local/bin/awg
RUN git clone https://github.com/amnezia-vpn/amneziawg-go amnezia && cd amnezia && \
    git checkout 1015ffbe5c7c17b1911521bdd9c8f63b8bfc5c11 && \
    go build -trimpath -ldflags="-s -w" -o /usr/local/bin/amneziawg-go .
RUN git clone --depth 1 --branch v26.10.31 https://github.com/XTLS/Xray-core xray && cd xray && \
    test "$(git rev-parse HEAD)" = a4a3dff5b20c2faae567b742c172c7b95e75c083 && \
    CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /usr/local/bin/xray ./main

FROM docker.io/library/debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates iproute2 nftables jq openvpn wireguard-tools util-linux && \
    rm -rf /var/lib/apt/lists/*
COPY --from=build /usr/local/bin/awg /usr/local/bin/amneziawg-go /usr/local/bin/xray /usr/local/bin/
COPY runtime/ /opt/gateway/
ENTRYPOINT ["/bin/bash", "/opt/gateway/start"]
