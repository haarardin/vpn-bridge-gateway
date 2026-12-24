# Build an isolated TUN configuration. Imported fallback routes could
# otherwise send selected destinations through a direct outbound.
(.outbounds // [.]) | map(select(.protocol == "vless" and
  .streamSettings.security == "reality")) |
if length != 1 then error("expected exactly one VLESS Reality outbound")
elif .[0].proxySettings or .[0].streamSettings.sockopt.dialerProxy
then error("chained proxies are unsupported")
else {
  log:{loglevel:"warning"},
  inbounds:[{protocol:"tun",settings:{name:"vpn0",mtu:1400}}],
  outbounds:.
} end
