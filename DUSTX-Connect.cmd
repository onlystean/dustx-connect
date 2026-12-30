@echo off
title DUSTX Connect
set "DUSTX_SELF=%~f0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$s=[IO.File]::ReadAllText($env:DUSTX_SELF); & ([scriptblock]::Create($s.Substring($s.IndexOf('#PS-'+'BEGIN'))))"
echo.
pause
exit /b
#PS-BEGIN
# Restores the reverse SSH tunnel from an enrolled DUSTX PC to its server.
# Order: direct connection, then public proxies that pass a live check.
# The server host key is pinned: a proxy can drop the traffic, not read or alter it.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Server = '138.124.124.252'
$Server6 = '2a0b:4140:9514::2'
$HostKey = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAyEUJaTeQ7dmtLycHLnar1Qx+l6NrXg9XHnLEGTdGOk'
$AssistantKey = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGTTrLQIUQ3U0mfBBSFxENwiQ0lDNBf+s75vmOBI3+WO'
$Lists = @(
  'https://raw.githubusercontent.com/onlystean/dustx-free-proxy/gh-pages/list.json',
  'https://onlystean.github.io/dustx-free-proxy/list.json',
  'https://cdn.jsdelivr.net/gh/onlystean/dustx-free-proxy@gh-pages/list.json')
$Snapshot = 'socks5|101.36.104.46|10808,socks5|101.36.104.239|10808,socks4|183.106.215.208|1080,socks5|123.58.219.171|10808,socks5|121.169.46.116|1090,socks4|202.160.174.83|1080,socks5|121.241.64.115|1080,socks5|183.106.215.208|1080,socks5|217.77.1.145|1080,socks5|82.180.146.251|10800,socks5|207.180.212.59|1080,socks5|57.128.231.218|1008,socks4|116.99.232.57|25522,socks4|115.79.27.18|1080,socks4|185.157.111.3|5678,socks4|217.77.1.145|1080,socks4|45.61.188.134|44499,socks4|5.58.253.49|1080,socks4|103.23.100.9|1080,socks4|57.128.231.218|1009,socks5|148.230.66.125|1080,socks4|31.42.6.125|5678,socks4|109.68.189.22|54643,socks4|103.140.83.101|4145,socks4|103.79.183.158|1080,socks4|187.60.37.14|1080,socks5|57.128.231.218|1005,socks4|110.34.1.212|1080,socks4|187.251.138.66|1080,socks5|57.128.231.218|1006,socks5|202.160.174.83|1080,socks4|125.25.82.207|5678,socks4|124.41.213.174|5678,socks4|202.166.196.105|48293,socks5|57.128.231.218|1007,socks4|202.5.50.151|1080,socks4|180.211.93.105|3108,socks4|202.5.37.29|1080,socks4|182.93.75.162|1080,socks5|45.61.188.134|44499,socks4|81.7.112.174|4145,socks4|77.65.50.118|34159,socks4|1.4.195.114|4145,socks4|57.128.231.218|1008,socks4|41.76.198.25|1080,socks4|31.43.63.70|4145,socks4|122.15.255.229|60606,socks4|45.116.230.79|4673,socks4|183.89.217.91|4153,socks4|49.0.80.24|1080,socks4|91.230.154.221|4145,socks4|79.175.41.237|1080,socks4|170.244.0.179|4145,socks4|198.12.33.248|1080,socks4|80.78.74.66|65530,socks4|185.14.149.33|4145,socks4|119.93.123.229|4145,socks4|109.224.12.170|52015,socks4|167.250.137.129|1080,socks4|47.85.37.60|1080,socks4|159.192.121.240|4145,socks4|213.6.68.210|4145,socks4|202.166.220.107|1080,socks4|165.16.192.202|1080,socks4|185.32.4.126|4153,socks4|83.220.46.106|4145,socks4|89.250.148.154|4145,socks4|188.191.18.66|1080,socks4|196.0.111.194|48009,socks4|37.52.13.164|5678,socks4|102.38.6.151|1080,socks5|72.56.89.214|443,socks5|5.83.158.235|8443,socks4|78.38.67.211|3636,socks5|57.128.231.218|1009,socks4|182.53.216.73|4145,socks4|101.255.87.2|1080,socks4|57.128.231.218|1007,socks4|180.191.49.73|1080,socks4|110.77.135.70|4145,socks4|109.248.131.121|1080,socks4|202.146.230.102|1080,socks4|57.128.231.218|1005,socks4|5.23.104.251|1080,socks4|49.207.177.65|5678,socks4|121.241.64.115|1080,socks4|213.231.5.20|1080,socks4|112.78.138.164|5678,socks4|179.189.246.165|5432,socks4|37.26.86.206|4145,socks4|82.137.245.41|1080,socks4|70.38.101.182|40000,socks4|41.223.234.116|37259,socks4|64.64.152.248|39593,socks4|109.106.196.250|4145,socks4|109.245.110.145|4145,socks4|139.5.71.164|1080,socks4|93.93.61.153|1080,socks4|197.156.229.82|1080,socks4|93.118.135.176|1080,socks4|196.0.111.186|46048,socks4|45.229.157.97|1080,socks4|105.235.201.234|32639,socks4|176.241.196.52|1080,socks4|46.8.48.143|1080,socks4|160.119.159.98|1080,socks4|177.253.226.210|1080,socks4|103.197.242.106|1080,socks4|50.238.47.86|32100,socks4|93.118.114.103|1080,socks4|103.149.75.82|1080,socks4|103.83.28.216|5678,socks4|103.157.116.179|10810,socks4|110.34.1.156|1080,socks4|190.104.8.142|14888,socks4|41.75.84.86|4153,socks4|220.132.41.160|1088,socks4|14.241.241.185|4145,socks4|103.162.184.251|1080,socks4|178.210.129.230|1080,socks5|70.38.101.182|40000,socks4|170.238.239.71|60606,socks4|41.190.92.50|60606,socks4|37.237.205.235|1080,socks4|179.189.249.61|5432,socks4|61.7.147.227|4145,socks4|124.248.164.36|1080,socks4|212.87.243.81|1080,socks4|213.149.154.213|5678,socks4|94.101.202.137|1080,socks4|103.76.190.37|31756,socks4|194.44.211.141|1080,socks4|212.50.19.150|4153,socks4|212.31.100.138|4153,socks5|78.83.157.168|1080,socks5|46.253.140.120|1080,socks4|93.118.148.135|1080,socks4|212.112.101.200|1080,socks4|190.220.25.42|4153,socks4|57.128.231.218|1006,socks4|41.139.159.185|1080,socks4|178.210.131.168|1080,socks4|176.235.182.90|1080,socks4|115.187.50.40|5678,socks4|110.38.232.147|1080,socks4|46.55.3.113|1080,socks4|102.36.231.77|1080,socks4|190.18.170.230|5678,socks4|125.209.110.83|1981,socks4|103.102.141.40|4145,socks4|46.252.38.247|1080,socks4|1.179.151.165|31948,socks4|102.0.44.46|1080,socks4|213.165.185.211|4153,socks4|88.87.79.18|3629,socks4|202.178.114.61|4145,socks4|84.2.239.42|4153,socks4|46.107.230.122|1080,socks4|115.85.86.114|5678,socks5|87.249.245.96|1080,socks4|45.238.57.1|3629,socks5|91.123.24.163|2080,socks4|103.18.78.158|1080,socks5|157.90.113.23|9052,socks4|117.198.221.34|4153,socks4|122.129.76.116|1080,socks4|103.180.241.252|1080,socks4|203.188.245.98|52837,socks4|187.251.238.214|1080,socks4|148.230.66.125|1080,socks4|203.190.8.59|1088,socks4|81.91.157.133|5678,socks4|46.232.249.209|40001,socks4|193.106.57.96|5678,socks4|202.142.176.130|1080,socks4|88.247.31.164|4153,socks4|202.162.197.57|4145,socks4|195.78.100.162|3629,socks4|186.225.149.90|4145,socks4|103.112.234.113|5678,socks4|178.48.13.177|80,socks4|1.179.172.45|31225,socks4|95.182.107.210|1080,socks4|183.88.240.139|4153,socks4|103.154.47.205|1080,socks4|177.54.239.13|4145,socks4|122.129.69.57|1080,socks4|121.139.218.165|43295,socks4|116.197.129.170|4145,socks4|88.213.214.254|4145,socks4|200.105.192.6|5678,socks4|181.143.31.242|1080,socks4|102.0.35.254|1080,socks4|182.16.171.42|51459,socks4|103.167.156.2|1080,socks4|124.105.55.176|30906,socks4|43.230.196.98|48200,socks4|103.136.170.31|1080,socks4|179.189.246.129|5432,socks4|103.166.173.228|1080,socks4|189.202.204.53|1080,socks4|45.190.13.12|1080,socks4|103.245.108.182|1080,socks4|190.12.95.170|37209,socks4|124.41.203.53|1080,socks4|85.117.32.166|4153,socks4|109.160.97.49|4145,socks4|196.0.113.10|31651,socks4|185.114.89.74|1080,socks4|203.172.120.179|1080,socks4|103.155.131.38|1080,socks4|202.166.217.89|1080,socks4|196.251.217.203|1080,socks4|113.161.185.160|1080,socks5|109.100.133.66|1080,socks4|200.125.40.38|5678,socks4|148.230.225.64|1080,socks4|190.13.147.241|5678,socks5|154.12.90.47|1080,socks4|96.9.88.130|4153,socks4|217.17.112.98|1080,socks4|125.25.57.57|4153,socks5|208.92.216.54|1080,socks4|202.178.125.219|1080,socks4|212.39.114.139|5678,socks4|81.16.9.222|3629,socks4|102.132.17.30|1080,socks4|190.144.224.182|44550,socks4|27.72.122.228|51067,socks5|138.68.60.8|1080,socks4|185.95.186.165|48293,socks4|88.245.138.87|1080,socks5|212.112.115.211|1080,socks4|46.29.116.3|4145,socks4|83.218.186.22|5678,socks4|36.88.242.103|1080,socks4|190.85.47.198|4145,socks5|134.209.29.120|1080,socks4|201.184.186.226|1080,socks4|103.234.26.74|1080,socks4|5.95.121.180|4153,socks4|177.93.72.82|4153,socks4|59.153.81.234|5678,socks4|36.95.245.81|5678,socks4|157.90.113.23|9052,socks4|198.50.21.40|4145,socks4|201.131.214.1|5678,socks4|85.192.62.252|1080,socks4|202.79.35.12|1080,socks5|148.230.166.45|1080,socks4|79.110.118.15|1080,socks4|103.162.196.117|5678,socks4|181.129.151.99|1080,socks4|89.186.8.107|1080,socks4|84.236.185.247|61710,socks4|103.167.66.82|1080,socks4|124.109.44.126|4145,socks4|94.247.241.70|51006,socks4|103.114.97.59|80,socks5|82.152.132.170|40000,socks4|177.66.43.189|4145,socks4|37.193.125.68|1090,socks4|110.34.28.123|1080,socks4|103.112.234.65|5678,socks4|175.100.101.110|1080,socks4|91.211.100.35|44744,socks5|181.129.93.14|1080,socks5|94.45.85.252|1080,socks4|82.132.19.108|4153,socks4|198.12.37.25|1080,socks4|129.205.244.158|1080,socks4|103.37.82.134|39873,socks4|148.230.133.130|1080,socks4|187.102.16.66|51327,socks4|92.62.74.75|1080,socks5|42.114.229.226|1080,socks5|177.253.83.186|1080,socks4|46.100.44.35|1086,socks4|109.235.188.171|1080,socks4|190.57.131.158|1080,socks5|177.247.9.82|1080,socks5|148.230.167.199|1080,socks4|189.50.138.10|5678,socks4|200.114.67.27|1080,socks4|138.252.181.109|1080,socks4|47.247.130.58|1080,socks5|149.248.18.106|1080,socks5|159.203.61.169|1080,socks4|200.8.235.10|4145,socks4|201.184.179.198|1080,socks5|139.162.78.109|1080,socks4|69.36.63.128|1080,socks4|165.0.100.149|5678,socks4|89.43.135.181|1080,socks4|202.62.41.228|1080,socks4|103.74.227.177|56417,socks4|149.3.104.46|1080,socks5|46.175.184.20|1080,socks4|58.65.167.165|4145,socks4|129.205.202.30|1080,socks4|101.109.245.200|4153,socks4|202.142.169.142|1080,socks5|198.199.86.11|1080,socks5|161.35.70.249|1080,socks4|77.232.155.2|1080,socks4|177.128.81.10|81,socks5|128.199.202.122|1080,socks4|118.174.14.65|44336,socks4|31.7.86.35|1080,socks4|124.105.29.181|13629,socks5|47.247.131.166|1080,socks4|124.41.226.10|1080,socks5|209.97.150.167|1080,socks4|200.215.160.210|5678,socks4|78.155.67.240|1080,socks4|64.49.67.164|5678,socks5|103.206.68.241|1080,socks4|200.188.246.122|60606,socks4|102.0.42.244|1080,socks4|180.180.216.90|5678,socks4|102.0.5.116|1080,socks4|103.61.102.126|1080,socks4|198.50.17.177|4145,socks4|202.144.134.150|5678,socks5|89.230.243.11|1080,socks4|45.70.188.10|4153,socks5|163.227.188.21|1080,socks4|80.210.40.21|1080,socks4|170.80.32.223|1080,socks4|103.86.1.25|4145,socks5|103.157.23.220|1080,socks4|103.245.110.83|1080,socks4|191.102.82.83|4153,socks4|185.110.142.164|1080,socks5|194.182.178.90|1080,socks4|91.92.78.207|4145,socks4|177.55.191.22|60606,socks5|139.59.1.14|1080,socks4|197.157.195.154|1080,socks5|139.100.18.39|1080,socks4|182.160.101.193|9090,socks4|210.22.100.242|1080,socks5|102.218.45.26|1080,socks4|110.34.3.194|1080,socks5|163.53.204.178|9813,socks4|12.109.102.86|64312,socks4|85.187.5.66|48293,socks4|119.93.82.236|1080,socks4|178.189.56.158|4153,socks4|80.78.78.106|65530,socks4|60.217.64.237|35292,socks4|103.162.91.78|1080,socks4|165.99.90.2|1080,socks4|196.216.133.18|1080,socks4|159.192.97.129|5678,socks5|47.85.13.198|1080,socks4|85.30.215.48|60541,socks5|202.166.205.232|1080,socks4|188.150.229.60|5678,socks5|203.189.151.98|1080,socks4|49.229.36.170|4153,socks4|181.57.178.146|1080,socks4|161.49.100.131|1080,socks5|187.251.130.145|1080,socks5|103.192.159.178|1080,socks4|150.129.109.14|5678,socks4|202.40.179.18|4145,socks5|41.72.199.215|1080,socks4|171.248.212.90|1080,socks4|103.178.120.53|1080,socks5|103.138.145.150|1999,socks4|187.210.136.88|4153,socks4|177.136.124.46|56113,socks4|170.81.141.254|61437,socks4|103.183.106.137|1080,socks4|80.78.73.142|65530,socks4|49.0.85.207|1080,socks5|1.0.171.167|1080,socks5|130.93.44.160|1080,socks4|148.230.247.156|1080,socks4|187.44.211.118|4153,socks5|170.81.70.121|1080,socks5|217.216.34.245|1081,socks5|103.176.187.228|9090,socks5|41.139.241.21|1080,socks5|38.172.125.42|1080,socks4|168.232.213.9|4153,socks4|82.152.132.48|40000,socks5|61.247.178.146|1080,socks4|95.46.105.163|4145,socks5|195.93.191.156|1080,socks5|177.253.163.98|1080,socks4|171.248.222.63|1080,socks4|186.216.195.1|4153,socks4|67.206.213.202|55555,socks5|190.9.183.10|1080,socks4|103.155.42.38|1080,socks5|89.148.196.156|1080,socks5|154.57.212.92|1080,socks5|46.33.34.225|1080,socks5|90.188.250.169|1080,socks5|129.222.104.186|1080,socks4|185.130.219.12|4153,socks4|200.16.211.68|4153,socks4|102.129.89.170|4145,socks4|103.59.200.26|4145,socks4|185.190.90.2|4145,socks5|45.71.15.149|1080,socks4|143.105.96.149|1080,socks4|202.166.219.182|1080,socks4|181.209.98.106|1080,socks4|202.5.39.76|1080,socks5|46.160.90.7|1080,socks5|78.187.157.235|1080,socks5|103.85.159.201|1080,socks5|148.227.101.68|1080,socks5|79.136.112.244|1080,socks5|31.145.83.2|1080,socks4|103.111.22.26|58563,socks5|187.251.233.237|1080,socks5|194.44.255.112|8090,socks5|83.69.80.63|8443,socks4|202.5.39.12|1080,socks5|185.199.97.65|1080,socks5|172.245.81.174|10808,socks5|188.128.86.74|1080,socks5|194.176.97.161|1080,socks4|92.255.190.64|4153,socks4|103.146.170.233|5678,socks5|67.210.146.50|11080,socks4|94.72.158.129|4153,socks4|27.72.152.132|1080,socks5|148.230.249.245|1080,socks5|177.253.103.74|1080,socks4|186.248.87.172|5678,socks4|27.77.226.124|1080,socks4|185.26.168.17|4153,socks4|180.148.210.77|1080,socks4|185.130.219.11|4153,socks4|187.251.225.75|1080,socks4|38.41.225.174|8888,socks4|46.167.149.108|1080,socks5|148.230.249.114|1080,socks4|185.196.178.238|60606,socks4|195.78.100.186|3629,socks5|103.36.49.29|1080,socks4|190.182.137.250|1085,socks4|103.231.105.158|4145,socks5|62.162.215.250|1080,socks5|170.150.238.163|1080,socks5|95.158.59.25|1080,socks4|103.86.1.2|4145,socks5|62.162.71.220|1080,socks5|20.83.154.79|7070,socks5|95.83.152.62|1080,socks4|200.50.249.224|4153,socks5|78.26.220.137|1080,socks5|185.174.17.62|1080,socks5|129.222.104.120|1080,socks5|110.34.2.40|1080,socks5|103.155.185.26|1088,socks5|195.95.151.252|1080,socks4|201.234.24.89|4153,socks4|179.27.86.36|4153,socks4|27.115.33.94|4153,socks4|14.241.182.44|5678,socks5|110.235.240.135|1080,socks5|31.192.68.194|1080,socks4|217.215.74.95|1080,socks4|80.92.227.185|5678,socks4|190.108.57.211|1085,socks4|211.22.151.163|60909,socks5|46.214.152.30|1080,socks5|102.69.146.59|7080,socks4|93.184.9.9|1080,socks5|83.69.2.36|1080,socks4|14.251.2.3|4153,socks5|68.104.184.104|1080,socks5|183.81.76.239|1080,socks5|194.177.28.66|10808,socks5|91.139.81.211|1080,socks4|46.160.89.114|1080,socks5|178.253.103.255|1080,socks4|119.17.204.225|1080,socks4|122.252.183.21|4153,socks4|180.149.95.214|4153,socks5|154.57.220.106|1080,socks4|172.86.84.97|1081,socks5|24.240.201.212|1080,socks4|79.98.32.110|1080,socks4|27.77.230.8|1080,socks5|115.75.38.173|1080,socks5|137.59.195.198|1080,socks5|35.234.14.192|5555,socks5|95.64.183.46|1080,socks4|27.77.225.193|1080,socks5|201.4.65.79|46266,socks5|80.72.21.44|1080,socks5|118.69.180.41|1080,socks4|103.1.105.10|4153,socks5|129.222.104.140|1080,socks4|70.60.132.130|5678,socks5|82.144.219.59|1080,socks4|171.247.98.145|1080,socks5|103.17.215.9|20021,socks5|175.107.30.110|1080,socks4|218.90.167.205|1080,socks4|102.64.116.254|4145,socks4|12.11.59.114|1080,socks4|185.130.219.10|4153,socks5|31.13.239.6|1080,socks4|178.183.64.178|1080,socks5|117.134.203.58|10800,socks5|195.13.182.211|443,socks5|137.63.233.122|1080,socks4|212.43.119.1|1080,socks5|109.107.166.207|30385,socks5|83.237.11.138|1080,socks5|124.41.231.181|1080,socks5|104.248.151.220|57554,socks5|5.172.72.52|1080,socks5|154.70.249.249|1080,socks5|185.143.176.162|1080,socks4|61.191.119.134|10800,socks4|190.93.188.194|1080,socks4|178.254.173.221|1080,socks4|178.254.173.24|1080,socks4|109.199.133.170|1080,socks5|85.122.120.119|30016,socks5|129.222.104.28|1080,socks5|31.169.30.214|1080,socks5|46.174.121.3|8090,socks5|103.4.95.90|1080,socks5|175.27.252.26|1080,socks5|130.255.95.177|4080,socks5|221.176.85.226|1080,socks5|221.176.85.227|1080,socks4|181.113.59.187|33333,socks4|31.170.19.4|4153,socks4|217.169.223.18|1080,socks5|203.99.54.238|1080,socks5|138.199.25.13|3903,socks5|31.128.238.62|1080,socks5|213.7.200.177|1080,socks4|111.125.154.22|1080,socks4|161.22.39.127|1080,socks5|102.0.42.122|1080,socks4|49.0.190.114|1080,socks5|46.235.83.76|1080,socks4|116.97.117.27|4153,socks5|193.33.157.5|1080,socks5|113.176.118.150|1080,socks5|110.93.205.254|1080,socks5|110.38.161.50|1080,socks5|182.50.168.171|1080'

function Say($text, $color = 'Gray') { Write-Host ((Get-Date -Format 'HH:mm:ss') + '  ' + $text) -ForegroundColor $color }

Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Threading;
public static class DustxRelay {
  static string target; static volatile string current; static TcpListener listener;
  static byte[] ReadN(Stream s, int n) {
    byte[] b = new byte[n]; int o = 0;
    while (o < n) { int r = s.Read(b, o, n - o); if (r <= 0) throw new IOException("closed"); o += r; }
    return b;
  }
  // route: "direct|host|port" or "http|host|port", "socks4|host|port", "socks5|host|port"
  static TcpClient Open(string route, int timeout) {
    string[] p = route.Split('|');
    IPAddress ip;
    if (!IPAddress.TryParse(p[1], out ip)) ip = Dns.GetHostAddresses(p[1])[0];
    TcpClient c = new TcpClient(ip.AddressFamily);
    try {
      IAsyncResult a = c.BeginConnect(ip, int.Parse(p[2]), null, null);
      if (!a.AsyncWaitHandle.WaitOne(timeout)) throw new IOException("timeout");
      c.EndConnect(a);
      c.NoDelay = true; c.ReceiveTimeout = timeout; c.SendTimeout = timeout;
      Stream s = c.GetStream();
      byte[] t = IPAddress.Parse(target).GetAddressBytes();
      if (p[0] == "http") {
        byte[] q = Encoding.ASCII.GetBytes("CONNECT " + target + ":22 HTTP/1.1\r\nHost: " + target + ":22\r\n\r\n");
        s.Write(q, 0, q.Length);
        StringBuilder h = new StringBuilder();
        while (!h.ToString().EndsWith("\r\n\r\n")) {
          if (h.Length > 8192) throw new IOException("header");
          h.Append((char)ReadN(s, 1)[0]);
        }
        string[] f = h.ToString().Split(' ');
        if (f.Length < 2 || !f[1].StartsWith("200")) throw new IOException("refused");
      } else if (p[0] == "socks5") {
        s.Write(new byte[] {5, 1, 0}, 0, 3);
        byte[] m = ReadN(s, 2); if (m[0] != 5 || m[1] != 0) throw new IOException("method");
        s.Write(new byte[] {5, 1, 0, 1, t[0], t[1], t[2], t[3], 0, 22}, 0, 10);
        byte[] r = ReadN(s, 4); if (r[1] != 0) throw new IOException("refused");
        int n = r[3] == 1 ? 4 : r[3] == 4 ? 16 : ReadN(s, 1)[0];
        ReadN(s, n + 2);
      } else if (p[0] == "socks4") {
        s.Write(new byte[] {4, 1, 0, 22, t[0], t[1], t[2], t[3], 0}, 0, 9);
        if (ReadN(s, 8)[1] != 90) throw new IOException("refused");
      }
      return c;
    } catch { c.Close(); throw; }
  }
  static bool Probe(string route, int timeout) {
    TcpClient c = null; Timer k = null;
    try {
      c = Open(route, timeout); TcpClient x = c;
      k = new Timer(delegate { x.Close(); }, null, timeout, Timeout.Infinite);
      return Encoding.ASCII.GetString(ReadN(c.GetStream(), 8)) == "SSH-2.0-";
    } catch { return false; }
    finally { if (k != null) k.Dispose(); if (c != null) c.Close(); }
  }
  // Returns up to "want" working routes, fastest first.
  public static string[] Check(string[] routes, int want, int timeout, int maxSeconds) {
    List<string> good = new List<string>(); int next = -1; int left = Math.Min(80, routes.Length);
    DateTime end = DateTime.UtcNow.AddSeconds(maxSeconds);
    for (int i = left; i > 0; i--) {
      Thread th = new Thread(delegate() {
        while (DateTime.UtcNow < end) {
          lock (good) { if (good.Count >= want) break; }
          int n = Interlocked.Increment(ref next); if (n >= routes.Length) break;
          if (Probe(routes[n], timeout)) lock (good) { good.Add(routes[n]); }
        }
        Interlocked.Decrement(ref left);
      }, 262144);
      th.IsBackground = true; th.Start();
    }
    while (DateTime.UtcNow < end && Interlocked.CompareExchange(ref left, 0, 0) > 0) {
      lock (good) { if (good.Count >= want) break; }
      Thread.Sleep(100);
    }
    lock (good) { return good.ToArray(); }
  }
  static void Pump(TcpClient a, TcpClient b) {
    try {
      byte[] buf = new byte[32768]; int n; Stream i = a.GetStream(), o = b.GetStream();
      while ((n = i.Read(buf, 0, buf.Length)) > 0) o.Write(buf, 0, n);
    } catch { } finally { a.Close(); b.Close(); }
  }
  static void Serve(TcpClient c) {
    try {
      TcpClient u = Open(current, 10000);
      u.ReceiveTimeout = 0; u.SendTimeout = 0; c.NoDelay = true;
      Thread t = new Thread(delegate() { Pump(u, c); }); t.IsBackground = true; t.Start();
      Pump(c, u);
    } catch { c.Close(); }
  }
  public static int Start(string host) {
    target = host; listener = new TcpListener(IPAddress.Loopback, 0); listener.Start();
    Thread t = new Thread(delegate() {
      while (true) {
        TcpClient c = listener.AcceptTcpClient();
        Thread w = new Thread(delegate() { Serve(c); }); w.IsBackground = true; w.Start();
      }
    });
    t.IsBackground = true; t.Start();
    return ((IPEndPoint)listener.LocalEndpoint).Port;
  }
  public static void Use(string route) { current = route; }
}
'@

function Get-ProxyRoutes {
  foreach ($url in $Lists) {
    try {
      $j = (Invoke-WebRequest -UseBasicParsing -TimeoutSec 12 -Uri $url).Content | ConvertFrom-Json
      $all = foreach ($c in $j.c.PSObject.Properties) { foreach ($e in $c.Value) { [pscustomobject]@{ r = ('{0}|{1}|{2}' -f $e[0], $e[1], $e[2]); s = [int]($e[0] -eq 'http'); q = -[int]$e[5]; ms = [int]$e[3] } } }
      $routes = @($all | Sort-Object s, q, ms | ForEach-Object { $_.r })
      if ($routes.Count) { Say ("Proxy list updated: {0} servers" -f $routes.Count); return $routes }
    } catch { Say ('List not reachable: ' + ([Uri]$url).Host) }
  }
  Say 'Using the proxy list built into this program.'
  return $Snapshot.Split(',')
}

function Read-Log($path) {
  try {
    $f = New-Object IO.FileStream($path, 'Open', 'Read', 'ReadWrite')
    try { (New-Object IO.StreamReader($f)).ReadToEnd() } finally { $f.Dispose() }
  } catch { '' }
}

# Result: lost (was connected), denied, busy, failed
function Connect-Route($route) {
  [DustxRelay]::Use($route)
  $log = Join-Path $Work 'ssh.log'
  Remove-Item -LiteralPath $log -ErrorAction SilentlyContinue
  $a = @('-v', '-F', $NullFile, '-N', '-T', '-i', $Key, '-p', $Port, '-o', 'HostName=127.0.0.1', '-o', "HostKeyAlias=$Server",
    '-o', 'StrictHostKeyChecking=yes', '-o', "UserKnownHostsFile=$Known", '-o', 'HostKeyAlgorithms=ssh-ed25519', '-o', 'UpdateHostKeys=no',
    '-o', 'IdentitiesOnly=yes', '-o', 'BatchMode=yes', '-o', 'ForwardAgent=no', '-o', 'ConnectTimeout=20', '-o', 'ServerAliveInterval=15',
    '-o', 'ServerAliveCountMax=3', '-o', 'ExitOnForwardFailure=yes', '-R', '127.0.0.1:2230:127.0.0.1:22', "dustx-recovery@$Server")
  $p = Start-Process -FilePath $Ssh -ArgumentList (($a | ForEach-Object { '"' + $_ + '"' }) -join ' ') -NoNewWindow -PassThru -RedirectStandardError $log
  try {
    for ($i = 0; $i -lt 90 -and -not $p.HasExited; $i++) {
      if ((Read-Log $log) -match 'remote forward success') {
        Say 'CONNECTED. Keep this window open. Tell Claude: connected' 'Green'
        $p.WaitForExit(); Say 'Connection lost, reconnecting...' 'Yellow'
        return 'lost'
      }
      Start-Sleep -Milliseconds 500
    }
    $text = Read-Log $log
    if ($text -match 'Permission denied') { return 'denied' }
    if ($text -match 'remote port forwarding failed') { return 'busy' }
    return 'failed'
  } finally { if (-not $p.HasExited) { $p.Kill() } }
}

#SETUP-BEGIN
$me = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Say 'Windows will ask for administrator rights. Press Yes.'
  Start-Process -FilePath $env:DUSTX_SELF -Verb RunAs
  return
}
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$NullFile = 'NUL'
$Work = Join-Path $env:ProgramData 'DustX-Recovery\Connect'
New-Item -ItemType Directory -Force -Path $Work | Out-Null
$Ssh = Join-Path $env:SystemRoot 'System32\OpenSSH\ssh.exe'
$Key = @("$env:ProgramData\DustX-Recovery\AutoTunnel\tunnel_ed25519", "$env:LOCALAPPDATA\DustX-Recovery\tunnel_ed25519") +
  @(Get-ChildItem "$env:SystemDrive\Users\*\AppData\Local\DustX-Recovery\tunnel_ed25519" -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }) +
  @("$Work\tunnel_ed25519") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $Key) {
  Write-Host ''
  Write-Host 'This PC was never connected to the DUSTX server.' -ForegroundColor Yellow
  Write-Host "Continuing gives the owner of $Server full administrator access to THIS PC."
  Write-Host 'Only continue if that server is yours.'
  if ((Read-Host 'Type YES to continue') -cne 'YES') { return }
  foreach ($n in 'OpenSSH.Client~~~~0.0.1.0', 'OpenSSH.Server~~~~0.0.1.0') {
    if ((Get-WindowsCapability -Online -Name $n).State -ne 'Installed') { Say "Installing $n"; Add-WindowsCapability -Online -Name $n | Out-Null }
  }
  $Key = "$Work\tunnel_ed25519"
  $i = New-Object Diagnostics.ProcessStartInfo
  $i.FileName = Join-Path $env:SystemRoot 'System32\OpenSSH\ssh-keygen.exe'
  $i.Arguments = '-q -t ed25519 -N "" -f "' + $Key + '"'; $i.UseShellExecute = $false
  [Diagnostics.Process]::Start($i).WaitForExit()
  & icacls.exe $Key /inheritance:r /grant:r '*S-1-5-18:F' '*S-1-5-32-544:F' | Out-Null
  $auth = Join-Path $env:ProgramData 'ssh\administrators_authorized_keys'
  $old = ''
  if (Test-Path -LiteralPath $auth) { Copy-Item -LiteralPath $auth -Destination ($auth + '.bak-' + (Get-Date -Format 'yyyyMMddHHmmss')); $old = [IO.File]::ReadAllText($auth).TrimEnd() + "`r`n" }
  New-Item -ItemType Directory -Force -Path (Split-Path $auth) | Out-Null
  if (-not $old.Contains($AssistantKey)) { [IO.File]::WriteAllText($auth, $old + $AssistantKey + " dustx-server`r`n") }
  & icacls.exe $auth /inheritance:r /grant:r '*S-1-5-18:F' '*S-1-5-32-544:F' | Out-Null
}
if (-not (Test-Path -LiteralPath $Ssh)) { throw 'Windows OpenSSH client is missing.' }
if ((Get-Service sshd).StartType -eq 'Disabled') { Set-Service sshd -StartupType Manual }
Start-Service sshd
#SETUP-END

$Known = Join-Path $Work 'known_hosts'
[IO.File]::WriteAllText($Known, "$Server $HostKey`n")
$Port = [DustxRelay]::Start($Server)
Say 'DUSTX Connect started'
while ($true) {
  $result = ''
  Say 'Trying a direct connection...'
  $direct = @([DustxRelay]::Check(@("direct|$Server|22", "direct|$Server6|22"), 2, 6000, 8))
  foreach ($r in $direct) { $result = Connect-Route $r; if ($result -ne 'failed') { break } }
  if ($result -in '', 'failed') {
    Say 'Direct connection does not work. Checking proxies, up to 60 seconds...'
    $good = @([DustxRelay]::Check(@(Get-ProxyRoutes), 12, 8000, 60))
    Say ("Working proxies found: {0}" -f $good.Count)
    foreach ($r in $good) {
      Say ('Connecting through ' + $r.Replace('|', ' '))
      $result = Connect-Route $r
      if ($result -ne 'failed') { break }
    }
  }
  if ($result -eq 'denied') {
    Say 'The server was reached, but this PC key is not registered yet.' 'Yellow'
    Write-Host 'Send this line to Claude and leave the window open:'
    Write-Host ((& (Join-Path (Split-Path $Ssh) 'ssh-keygen') -y -f $Key) -join '') -ForegroundColor Cyan
    Start-Sleep 60
  } elseif ($result -eq 'busy') { Say 'The server still holds an older tunnel. Retrying in 30 seconds...'; Start-Sleep 30 }
  elseif ($result -ne 'lost') { Say 'No route worked. Retrying in 15 seconds...' 'Yellow'; Start-Sleep 15 }
  else { Start-Sleep 3 }
}
