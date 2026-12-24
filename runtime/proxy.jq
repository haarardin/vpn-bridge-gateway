def listener($protocol; $port):
  {listen:"0.0.0.0",port:$port,protocol:$protocol,settings:{}};
{
  log:{loglevel:"warning"},
  dns:{servers:[$dns],queryStrategy:"UseIPv4"},
  inbounds:[
    (if $socks != "" then listener("socks";($socks|tonumber)) else empty end),
    (if $http != "" then listener("http";($http|tonumber)) else empty end)
  ],
  outbounds:[{protocol:"freedom",streamSettings:{sockopt:{domainStrategy:"ForceIPv4"}}}]
}
