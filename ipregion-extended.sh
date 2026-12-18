#!/usr/bin/env bash
# IPRegion Extended — standalone diagnostic, based on Davoyan/ipregion
# Original project: https://github.com/vernette/ipregion
# Upstream fork: https://github.com/Davoyan/ipregion
# Reviewed revision: SHA-256 17eb73e776f7ab292e30f12223a78c8f25a0ed6808e8204434d122f06e4b4b0e
#
# MIT License
# Copyright (c) 2024 Nikita Skryabin
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

# No root access, installation, config modification, or credential collection.
# A country result is a source's reported country or locale hint, not proof
# of service availability. HTTP results indicate endpoint reachability only.
# Bash 4+, curl, jq and standard Linux utilities required.

if (( BASH_VERSINFO[0] < 4 )); then
  printf '%s\n' 'Bash 4+ required.' >&2
  exit 1
fi
LC_ALL=C
export LC_ALL
VERSION=3
GROUP=all
ONLY=both
TIMEOUT=6
PROXY=''
INTERFACE=''
DOH=''
JSON=false
VERBOSE=false
SHOW_IP=false
EXTERNAL_IPV4=''
EXTERNAL_IPV6=''
ASN4='null'
ASN6='null'
declare -a ROWS=()
declare -a RUN_FAMILIES=()
USER_AGENT='Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36'

declare -A COUNTRY_NAMES=(
  [AF]="Afghanistan"
  [AX]="Åland Islands"
  [AL]="Albania"
  [DZ]="Algeria"
  [AS]="American Samoa"
  [AD]="Andorra"
  [AO]="Angola"
  [AI]="Anguilla"
  [AQ]="Antarctica"
  [AG]="Antigua and Barbuda"
  [AR]="Argentina"
  [AM]="Armenia"
  [AW]="Aruba"
  [AU]="Australia"
  [AT]="Austria"
  [AZ]="Azerbaijan"
  [BS]="Bahamas"
  [BH]="Bahrain"
  [BD]="Bangladesh"
  [BB]="Barbados"
  [BY]="Belarus"
  [BE]="Belgium"
  [BZ]="Belize"
  [BJ]="Benin"
  [BM]="Bermuda"
  [BT]="Bhutan"
  [BO]="Bolivia"
  [BQ]="Bonaire, Sint Eustatius and Saba"
  [BA]="Bosnia and Herzegovina"
  [BW]="Botswana"
  [BV]="Bouvet Island"
  [BR]="Brazil"
  [IO]="British Indian Ocean Territory"
  [BN]="Brunei Darussalam"
  [BG]="Bulgaria"
  [BF]="Burkina Faso"
  [BI]="Burundi"
  [CV]="Cabo Verde"
  [KH]="Cambodia"
  [CM]="Cameroon"
  [CA]="Canada"
  [KY]="Cayman Islands"
  [CF]="Central African Republic"
  [TD]="Chad"
  [CL]="Chile"
  [CN]="China"
  [CX]="Christmas Island"
  [CC]="Cocos (Keeling) Islands"
  [CO]="Colombia"
  [KM]="Comoros"
  [CG]="Congo"
  [CD]="Congo (Democratic Republic of the)"
  [CK]="Cook Islands"
  [CR]="Costa Rica"
  [CI]="Côte d'Ivoire"
  [HR]="Croatia"
  [CU]="Cuba"
  [CW]="Curaçao"
  [CY]="Cyprus"
  [CZ]="Czech Republic"
  [DK]="Denmark"
  [DJ]="Djibouti"
  [DM]="Dominica"
  [DO]="Dominican Republic"
  [EC]="Ecuador"
  [EG]="Egypt"
  [SV]="El Salvador"
  [GQ]="Equatorial Guinea"
  [ER]="Eritrea"
  [EE]="Estonia"
  [SZ]="Eswatini"
  [ET]="Ethiopia"
  [FK]="Falkland Islands (Malvinas)"
  [FO]="Faroe Islands"
  [FJ]="Fiji"
  [FI]="Finland"
  [FR]="France"
  [GF]="French Guiana"
  [PF]="French Polynesia"
  [TF]="French Southern Territories"
  [GA]="Gabon"
  [GM]="Gambia"
  [GE]="Georgia"
  [DE]="Germany"
  [GH]="Ghana"
  [GI]="Gibraltar"
  [GR]="Greece"
  [GL]="Greenland"
  [GD]="Grenada"
  [GP]="Guadeloupe"
  [GU]="Guam"
  [GT]="Guatemala"
  [GG]="Guernsey"
  [GN]="Guinea"
  [GW]="Guinea-Bissau"
  [GY]="Guyana"
  [HT]="Haiti"
  [HM]="Heard Island and McDonald Islands"
  [VA]="Holy See"
  [HN]="Honduras"
  [HK]="Hong Kong"
  [HU]="Hungary"
  [IS]="Iceland"
  [IN]="India"
  [ID]="Indonesia"
  [IR]="Iran"
  [IQ]="Iraq"
  [IE]="Ireland"
  [IM]="Isle of Man"
  [IL]="Israel"
  [IT]="Italy"
  [JM]="Jamaica"
  [JP]="Japan"
  [JE]="Jersey"
  [JO]="Jordan"
  [KZ]="Kazakhstan"
  [KE]="Kenya"
  [KI]="Kiribati"
  [KP]="Korea (Democratic People's Republic of)"
  [KR]="Korea (Republic of)"
  [KW]="Kuwait"
  [KG]="Kyrgyzstan"
  [LA]="Lao People's Democratic Republic"
  [LV]="Latvia"
  [LB]="Lebanon"
  [LS]="Lesotho"
  [LR]="Liberia"
  [LY]="Libya"
  [LI]="Liechtenstein"
  [LT]="Lithuania"
  [LU]="Luxembourg"
  [MO]="Macao"
  [MG]="Madagascar"
  [MW]="Malawi"
  [MY]="Malaysia"
  [MV]="Maldives"
  [ML]="Mali"
  [MT]="Malta"
  [MH]="Marshall Islands"
  [MQ]="Martinique"
  [MR]="Mauritania"
  [MU]="Mauritius"
  [YT]="Mayotte"
  [MX]="Mexico"
  [FM]="Micronesia (Federated States of)"
  [MD]="Moldova"
  [MC]="Monaco"
  [MN]="Mongolia"
  [ME]="Montenegro"
  [MS]="Montserrat"
  [MA]="Morocco"
  [MZ]="Mozambique"
  [MM]="Myanmar"
  [NA]="Namibia"
  [NR]="Nauru"
  [NP]="Nepal"
  [NL]="Netherlands"
  [NC]="New Caledonia"
  [NZ]="New Zealand"
  [NI]="Nicaragua"
  [NE]="Niger"
  [NG]="Nigeria"
  [NU]="Niue"
  [NF]="Norfolk Island"
  [MK]="North Macedonia"
  [MP]="Northern Mariana Islands"
  [NO]="Norway"
  [OM]="Oman"
  [PK]="Pakistan"
  [PW]="Palau"
  [PS]="Palestine"
  [PA]="Panama"
  [PG]="Papua New Guinea"
  [PY]="Paraguay"
  [PE]="Peru"
  [PH]="Philippines"
  [PN]="Pitcairn"
  [PL]="Poland"
  [PT]="Portugal"
  [PR]="Puerto Rico"
  [QA]="Qatar"
  [RE]="Réunion"
  [RO]="Romania"
  [RU]="Russia"
  [RW]="Rwanda"
  [BL]="Saint Barthélemy"
  [SH]="Saint Helena"
  [KN]="Saint Kitts and Nevis"
  [LC]="Saint Lucia"
  [MF]="Saint Martin (French part)"
  [PM]="Saint Pierre and Miquelon"
  [VC]="Saint Vincent and the Grenadines"
  [WS]="Samoa"
  [SM]="San Marino"
  [ST]="Sao Tome and Principe"
  [SA]="Saudi Arabia"
  [SN]="Senegal"
  [RS]="Serbia"
  [SC]="Seychelles"
  [SL]="Sierra Leone"
  [SG]="Singapore"
  [SX]="Sint Maarten (Dutch part)"
  [SK]="Slovakia"
  [SI]="Slovenia"
  [SB]="Solomon Islands"
  [SO]="Somalia"
  [ZA]="South Africa"
  [GS]="South Georgia and the South Sandwich Islands"
  [SS]="South Sudan"
  [ES]="Spain"
  [LK]="Sri Lanka"
  [SD]="Sudan"
  [SR]="Suriname"
  [SJ]="Svalbard and Jan Mayen"
  [SE]="Sweden"
  [CH]="Switzerland"
  [SY]="Syrian Arab Republic"
  [TW]="Taiwan"
  [TJ]="Tajikistan"
  [TZ]="Tanzania"
  [TH]="Thailand"
  [TL]="Timor-Leste"
  [TG]="Togo"
  [TK]="Tokelau"
  [TO]="Tonga"
  [TT]="Trinidad and Tobago"
  [TN]="Tunisia"
  [TR]="Turkey"
  [TM]="Turkmenistan"
  [TC]="Turks and Caicos Islands"
  [TV]="Tuvalu"
  [UG]="Uganda"
  [UA]="Ukraine"
  [AE]="United Arab Emirates"
  [GB]="United Kingdom"
  [US]="United States"
  [UM]="United States Minor Outlying Islands"
  [UY]="Uruguay"
  [UZ]="Uzbekistan"
  [VU]="Vanuatu"
  [VE]="Venezuela"
  [VN]="Vietnam"
  [VG]="Virgin Islands (British)"
  [VI]="Virgin Islands (U.S.)"
  [WF]="Wallis and Futuna"
  [EH]="Western Sahara"
  [YE]="Yemen"
  [ZM]="Zambia"
  [ZW]="Zimbabwe"
  [XK]="Kosovo"
  [EU]="European Union"
  [WW]="Worldwide"
)

# Each GeoIP record contains a stable label, HTTPS endpoint, and extraction rule.
# {ip} refers to the externally observed address in the requested family.
declare -a GEO_IDS=(MAXMIND RIPE IPINFO CLOUDFLARE IPREGISTRY IPAPI_CO IPLOCATION COUNTRY_IS GEOAPIFY GEOJS IPAPI_IS IPBASE IPQUERY IPWHO IPAPI_COM TWOIP DBIP IPSB IPGUIDE)
declare -A GEO_NAMES=(
  [MAXMIND]='MaxMind (demo)' [RIPE]='RIPE RDAP (registration)'
  [IPINFO]='IPinfo (demo)' [CLOUDFLARE]='Cloudflare'
  [IPREGISTRY]='IPregistry (demo)' [IPAPI_CO]='ipapi.co'
  [IPLOCATION]='IPLocation.com' [COUNTRY_IS]='Country.is'
  [GEOAPIFY]='Geoapify (demo)' [GEOJS]='GeoJS'
  [IPAPI_IS]='ipapi.is' [IPBASE]='ipbase.com' [IPQUERY]='IPQuery'
  [IPWHO]='ipwho.is' [IPAPI_COM]='ip-api.com (demo)' [TWOIP]='2ip.io'
  [DBIP]='DB-IP' [IPSB]='IP.SB' [IPGUIDE]='IP.Guide'
)
declare -A GEO_URL=(
  [MAXMIND]='https://geoip.maxmind.com/geoip/v2.1/city/me'
  [RIPE]='https://rdap.db.ripe.net/ip/{ip}'
  [IPINFO]='https://ipinfo.io/widget/demo/{ip}'
  [CLOUDFLARE]='https://www.cloudflare.com/cdn-cgi/trace'
  [IPREGISTRY]='https://api.ipregistry.co/{ip}?hostname=true&key=sb69ksjcajfs4c'
  [IPAPI_CO]='https://ipapi.co/{ip}/json'
  [IPLOCATION]='https://iplocation.com'
  [COUNTRY_IS]='https://api.country.is/{ip}'
  [GEOAPIFY]='https://api.geoapify.com/v1/ipinfo?ip={ip}&apiKey=b8568cb9afc64fad861a69edbddb2658'
  [GEOJS]='https://get.geojs.io/v1/ip/country.json?ip={ip}'
  [IPAPI_IS]='https://api.ipapi.is/?q={ip}'
  [IPBASE]='https://api.ipbase.com/v2/info?ip={ip}'
  [IPQUERY]='https://api.ipquery.io/{ip}'
  [IPWHO]='https://ipwho.is/{ip}'
  [IPAPI_COM]='https://demo.ip-api.com/json/{ip}?fields=countryCode'
  [TWOIP]='https://api.2ip.io'
  [DBIP]='https://api.db-ip.com/v2/free/{ip}'
  [IPSB]='https://api.ip.sb/geoip/{ip}'
  [IPGUIDE]='https://ip.guide/{ip}'
)
declare -A GEO_FILTER=(
  [MAXMIND]='.country.iso_code' [RIPE]='.country'
  [IPINFO]='.data.country' [IPREGISTRY]='.location.country.code'
  [IPAPI_CO]='.country' [IPLOCATION]='.country_code'
  [COUNTRY_IS]='.country' [GEOAPIFY]='.country.iso_code'
  [GEOJS]='if type=="array" then .[0].country else .country end'
  [IPAPI_IS]='.location.country_code // .country // .cc' [IPBASE]='.data.location.country.alpha2'
  [IPQUERY]='.location.country_code' [IPWHO]='.country_code'
  [IPAPI_COM]='.countryCode' [TWOIP]='.code'
  [DBIP]='.countryCode' [IPSB]='.country_code' [IPGUIDE]='.location.country'
)
# Existing upstream checks, with their limitations shown in their labels.
declare -a CUSTOM_IDS=(Google GoogleCaptcha YouTube YouTubePremium YouTubeMusic Twitch ChatGPT Netflix Spotify SpotifySignup Deezer Reddit RedditGuest Prime Apple Steam PlayStation TikTok Ookla JetBrains Bing)
declare -A CUSTOM_NAMES=(
  [Google]='Google (locale hint)' [GoogleCaptcha]='Google Search CAPTCHA'
  [YouTube]='YouTube' [YouTubePremium]='YouTube Premium restriction'
  [YouTubeMusic]='YouTube Music restriction' [Twitch]='Twitch'
  [ChatGPT]='ChatGPT (region hint)' [Netflix]='Netflix / Fast.com (client)'
  [Spotify]='Spotify' [SpotifySignup]='Spotify Signup'
  [Deezer]='Deezer' [Reddit]='Reddit country'
  [RedditGuest]='Reddit guest HTTP' [Prime]='Amazon Prime Video'
  [Apple]='Apple' [Steam]='Steam' [PlayStation]='PlayStation'
  [TikTok]='TikTok' [Ookla]='Ookla Speedtest'
  [JetBrains]='JetBrains' [Bing]='Microsoft Bing (locale hint)'
)
declare -a CDN_IDS=(CloudflarePOP YouTubeCDN NetflixCDN)
declare -A CDN_NAMES=(
  [CloudflarePOP]='Cloudflare POP (IATA)' [YouTubeCDN]='YouTube CDN (IATA)'
  [NetflixCDN]='Netflix / Fast.com (edge country)'
)
# Single unauthenticated HTTPS GET per endpoint; never bypass challenges.
# Status records do NOT indicate account-level or subscription access.
declare -a HTTP_IDS=(ChatGPT OpenAIAPI Claude Gemini Copilot Perplexity DeepSeek Grok HuggingFace GoogleSearch YouTube Telegram Discord X Instagram Facebook WhatsApp LinkedIn Reddit TikTok Netflix DisneyPlus PrimeVideo Max Spotify Steam EpicGames GitHub GitLab DockerHub DockerRegistry Microsoft AzurePortal AWSConsole JetBrains PyPI NPM GooglePlay Apple)
declare -A HTTP_URL=(
  [ChatGPT]='https://chatgpt.com/'
  [OpenAIAPI]='https://api.openai.com/v1/models'
  [Claude]='https://claude.ai/'
  [Gemini]='https://gemini.google.com/'
  [Copilot]='https://copilot.microsoft.com/'
  [Perplexity]='https://www.perplexity.ai/'
  [DeepSeek]='https://chat.deepseek.com/'
  [Grok]='https://grok.com/'
  [HuggingFace]='https://huggingface.co/'
  [GoogleSearch]='https://www.google.com/'
  [YouTube]='https://www.youtube.com/'
  [Telegram]='https://web.telegram.org/'
  [Discord]='https://discord.com/'
  [X]='https://x.com/'
  [Instagram]='https://www.instagram.com/'
  [Facebook]='https://www.facebook.com/'
  [WhatsApp]='https://web.whatsapp.com/'
  [LinkedIn]='https://www.linkedin.com/'
  [Reddit]='https://www.reddit.com/'
  [TikTok]='https://www.tiktok.com/'
  [Netflix]='https://www.netflix.com/'
  [DisneyPlus]='https://www.disneyplus.com/'
  [PrimeVideo]='https://www.primevideo.com/'
  [Max]='https://www.max.com/'
  [Spotify]='https://open.spotify.com/'
  [Steam]='https://store.steampowered.com/'
  [EpicGames]='https://store.epicgames.com/'
  [GitHub]='https://github.com/'
  [GitLab]='https://gitlab.com/'
  [DockerHub]='https://hub.docker.com/'
  [DockerRegistry]='https://registry-1.docker.io/v2/'
  [Microsoft]='https://www.microsoft.com/'
  [AzurePortal]='https://portal.azure.com/'
  [AWSConsole]='https://console.aws.amazon.com/'
  [JetBrains]='https://www.jetbrains.com/'
  [PyPI]='https://pypi.org/'
  [NPM]='https://registry.npmjs.org/'
  [GooglePlay]='https://play.google.com/'
  [Apple]='https://www.apple.com/'
)

usage() {
  cat <<'HELP'
IPRegion Extended
Usage: bash ipregion-extended.sh [OPTIONS]
  -h, --help              Show help
  -v, --verbose           Progress and network diagnostics to stderr
  -j, --json              JSON v3 (full public IPs; structured reputation group)
  -g, --group GROUP       primary | custom | cdn | http | reputation | all (default: all)
  -t, --timeout SEC       Per HTTP attempt, 1..120 (default: 6)
  -4, --ipv4              IPv4 only
  -6, --ipv6              IPv6 only
  -p, --proxy HOST:PORT   SOCKS5 proxy, local target DNS; honors -4/-6
  -i, --interface IF      Bind outgoing connections to selected interface
  --doh-url HTTPS_URL     Optional custom DoH resolver; off by default
  --show-ip               Show full public IPs in text output
  --version               Print version
Direct mode ignores ambient proxy environment variables and ~/.curlrc.
SOCKS5 uses local DNS (or selected DoH); this does not test Xray DNS routing.
HTTP results: status of first HTTPS response, no redirects followed.
401/403/429 prove an HTTP response was received, not successful service access.
Country/locale results are estimates. Null/N/A = no usable evidence.
Reputation: IPQuery, proxycheck.io, GreyNoise Community (IPv4 only) without keys.
Optional keys via environment: GREYNOISE_API_KEY, PROXYCHECK_API_KEY.
No keys are required for the reputation group. No scores are averaged.
No abuse reports are submitted.
Each tested endpoint learns the source IP. No privileged commands are run.
HELP
}
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
log() { if $VERBOSE; then printf '%s\n' "$*" >&2; fi; }
progress() {
  if $VERBOSE; then log "$*"
  elif ! $JSON && [[ -t 2 ]]; then printf '\r%-90s' "$*" >&2
  fi
}

parse_args() {
  local arg
  while (($#)); do
    arg=$1
    case "$arg" in
      -h|--help) usage; exit 0 ;;
      --version) printf 'IPRegion Extended %s\n' "$VERSION"; exit 0 ;;
      -j|--json) JSON=true; shift ;;
      -v|--verbose) VERBOSE=true; shift ;;
      --show-ip) SHOW_IP=true; shift ;;
      -4|--ipv4) [[ $ONLY != 6 ]] || die '-4 and -6 are mutually exclusive'; ONLY=4; shift ;;
      -6|--ipv6) [[ $ONLY != 4 ]] || die '-4 and -6 are mutually exclusive'; ONLY=6; shift ;;
      -g|--group|-t|--timeout|-p|--proxy|-i|--interface|--doh-url)
        (($# >= 2)) && [[ -n $2 && $2 != -* ]] || die "Missing value for $arg"
        case "$arg" in
          -g|--group)
            case "$2" in primary|custom|cdn|http|reputation|all) GROUP=$2;; *) die "Unknown group: $2";; esac ;;
          -t|--timeout)
            [[ $2 =~ ^[1-9][0-9]{0,2}$ ]] && (( 10#$2 <= 120 )) || die 'Timeout must be 1..120 seconds'
            TIMEOUT=$((10#$2)) ;;
          -p|--proxy)
            [[ $2 =~ ^([a-zA-Z0-9_.-]+|\[[0-9A-Fa-f:]+\]):[1-9][0-9]{0,4}$ ]] || die 'Proxy must be host:port (IPv6 host in brackets)'
            (( ${2##*:} <= 65535 )) || die 'Invalid proxy port'
            PROXY=$2 ;;
          -i|--interface) INTERFACE=$2 ;;
          --doh-url) [[ $2 == https://* ]] || die 'DoH requires an HTTPS URL'; DOH=$2 ;;
        esac
        shift 2 ;;
      *) die "Unknown option: $arg" ;;
    esac
  done
}
# All requests pass through a single transport function. No unexpected direct
# connection if explicit proxy fails. -q must be the first curl option.
build_curl() {
  local family=$1
  CURL_ARGS=(-q --silent --show-error --compressed --proto '=https' --proto-redir '=https'
    "--ipv$family" --connect-timeout "$TIMEOUT" --max-time "$TIMEOUT"
    --user-agent "$USER_AGENT" --noproxy '' --retry 0)
  if [[ -n $PROXY ]]; then
    CURL_ARGS+=(--proxy "socks5://$PROXY")
  else
    CURL_ARGS+=(--proxy '')
  fi
  [[ -n $INTERFACE ]] && CURL_ARGS+=(--interface "$INTERFACE")
  [[ -n $DOH ]] && CURL_ARGS+=(--doh-url "$DOH")
  return 0
}
# Stores response metadata and body in globals local to calling shell.
# Body, header, and status-only modes. No response execution.
request() {
  local family=$1 mode=$2 url=$3 raw rc
  shift 3
  build_curl "$family"
  local -a opts=()
  case "$mode" in
    body) opts=(--max-filesize 8388608) ;;
    headers) opts=(--head --max-filesize 8388608) ;;
    status) opts=(--output /dev/null --max-filesize 8388608) ;;
    *) return 2 ;;
  esac
  raw=$(curl "${CURL_ARGS[@]}" "${opts[@]}" "$@" --write-out $'\n%{http_code}' --url "$url" 2>/dev/null)
  rc=$?
  RESPONSE_STATUS=${raw##*$'\n'}
  RESPONSE_BODY=${raw%$'\n'*}
  RESPONSE_RC=$rc
  [[ $RESPONSE_STATUS =~ ^[0-9]{3}$ ]] || RESPONSE_STATUS=000
  if ((rc != 0)); then
    RESPONSE_BODY=''
    log "  IPv$family: curl exit $rc (HTTP $RESPONSE_STATUS)"
    return 1
  fi
  [[ $RESPONSE_STATUS == 2* ]] || log "  IPv$family: HTTP $RESPONSE_STATUS"
  return 0
}

body() {
  request "$1" body "$2" "${@:3}" && [[ $RESPONSE_STATUS == 2* ]] && printf '%s' "$RESPONSE_BODY"
}
json_field() {
  jq -er "$2 | select(type == \"string\" or type == \"number\" or type == \"boolean\")" <<<"$1" 2>/dev/null
}
country_code() {
  local code=${1^^}
  code=${code//$'\r'/}
  [[ $code =~ ^[A-Z]{2}$ && -n ${COUNTRY_NAMES[$code]+yes} ]] && printf '%s' "$code"
}
# Reject ambiguous country fields rather than pick an arbitrary match.
unique_code() {
  local value first='' cleaned
  while IFS= read -r value; do
    cleaned=$(country_code "$value")
    [[ -n $cleaned ]] || continue
    if [[ -n $first && $first != "$cleaned" ]]; then return 1; fi
    first=$cleaned
  done
  [[ -n $first ]] && printf '%s' "$first"
}
valid_ip() {
  local ip=$1 family=$2 part tail
  local -a parts=() left=() right=()
  if [[ $family == 4 ]]; then
    [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
    IFS=. read -ra parts <<<"$ip"
    for part in "${parts[@]}"; do
      (( 10#$part <= 255 )) || return 1
    done
  else
    [[ $ip =~ ^[A-Fa-f0-9:]+$ && $ip == *:* && $ip != *:::* ]] || return 1
    if [[ $ip == *::* ]]; then
      tail=${ip#*::}
      [[ $tail != *::* && $tail != :* && $tail != *: ]] || return 1
      IFS=: read -ra left <<<"${ip%%::*}"
      IFS=: read -ra right <<<"$tail"
      parts=("${left[@]}" "${right[@]}")
      (( ${#parts[@]} < 8 )) || return 1
    else
      [[ $ip != :* && $ip != *: ]] || return 1
      IFS=: read -ra parts <<<"$ip"
      (( ${#parts[@]} == 8 )) || return 1
    fi
    for part in "${parts[@]}"; do
      [[ $part =~ ^[A-Fa-f0-9]{1,4}$ ]] || return 1
    done
  fi
  return 0
}
discover_ip() {
  local family=$1 url value best='' best_n=0 total=0
  local -a urls=('https://api64.ipify.org/' 'https://ident.me/' 'https://ifconfig.me/ip')
  local -A votes=()
  for url in "${urls[@]}"; do
    value=$(body "$family" "$url")
    value=${value//$'\r'/}
    value=${value//$'\n'/}
    if valid_ip "$value" "$family"; then
      value=${value,,}
      votes[$value]=$(( ${votes[$value]:-0} + 1 ))
      ((total++))
      if (( votes[$value] > best_n )); then best=$value; best_n=${votes[$value]}; fi
      if ((best_n >= 2)); then printf '%s' "$best"; return 0; fi
    fi
  done
  if ((total == 1)); then
    printf 'Warning: IPv%s address confirmed by only one provider.\n' "$family" >&2
    printf '%s' "$best"
  elif ((total > 1)); then
    printf 'Warning: conflicting public IPv%s addresses; no consensus.\n' "$family" >&2
  fi
}
get_ip() { if [[ $1 == 4 ]]; then printf '%s' "$EXTERNAL_IPV4"; else printf '%s' "$EXTERNAL_IPV6"; fi; }

get_asn() {
  local family=$1 ip response
  ip=$(get_ip "$family")
  [[ -n $ip ]] || { printf 'null'; return; }
  response=$(body "$family" "https://api.ip.sb/geoip/$ip")
  jq -ce 'select(type=="object" and .asn != null) | {number:.asn, organization:(.asn_organization // .organization // null)}' <<<"$response" 2>/dev/null || printf 'null'
}

geo_lookup() {
  local family=$1 id=$2 ip url response raw
  ip=$(get_ip "$family")
  [[ -n $ip ]] || return 1
  url=${GEO_URL[$id]//\{ip\}/$ip}
  local -a extra=()
  case "$id" in
    MAXMIND) extra=(--header 'Referer: https://www.maxmind.com/') ;;
    IPREGISTRY) extra=(--header 'Origin: https://ipregistry.co') ;;
    IPAPI_COM) extra=(--header 'Origin: https://ip-api.com') ;;
    IPLOCATION) extra=(--data-urlencode "ip=$ip") ;;
  esac
  response=$(body "$family" "$url" "${extra[@]}")
  if [[ $id == CLOUDFLARE ]]; then
    raw=$(sed -n 's/^loc=//p' <<<"$response")
  else
    raw=$(json_field "$response" "${GEO_FILTER[$id]}")
  fi
  if [[ $id == IPGUIDE || $id == IPAPI_IS ]]; then
    # Anonymous ipapi.is and IP.Guide return country names. The keyed
    # ipapi.is response may instead provide an ISO code.
    local direct
    direct=$(country_code "$raw")
    if [[ -n $direct ]]; then printf '%s' "$direct"; return 0; fi
    case "${raw,,}" in
      czechia) printf CZ; return 0 ;;
      'united states of america') printf US; return 0 ;;
      'russian federation') printf RU; return 0 ;;
      'south korea') printf KR; return 0 ;;
      'north korea') printf KP; return 0 ;;
      'türkiye') printf TR; return 0 ;;
      'viet nam') printf VN; return 0 ;;
    esac
    local code
    for code in "${!COUNTRY_NAMES[@]}"; do
      if [[ ${COUNTRY_NAMES[$code],,} == "${raw,,}" ]]; then
        printf '%s' "$code"
        return 0
      fi
    done
    return 1
  fi
  country_code "$raw"
}

http_probe() {
  local family=$1 url=$2
  if request "$family" status "$url"; then
    if [[ $RESPONSE_STATUS != 000 ]]; then printf 'HTTP %s' "$RESPONSE_STATUS"; return; fi
  fi
  if [[ $RESPONSE_STATUS != 000 ]]; then
    printf 'HTTP %s (curl %s)' "$RESPONSE_STATUS" "$RESPONSE_RC"
    return
  fi
  case "$RESPONSE_RC" in
    5) printf 'Proxy DNS error' ;;
    6) printf 'DNS error' ;;
    7) printf 'Connection failed' ;;
    28) printf 'Timeout' ;;
    35|51|60|77|83|90|91) printf 'TLS error (curl %s)' "$RESPONSE_RC" ;;
    97) printf 'SOCKS error' ;;
    0) printf 'No HTTP response' ;;
    *) printf 'curl error %s' "$RESPONSE_RC" ;;
  esac
}

# The upstream uses undocumented site endpoints and HTML patterns. A missing
# field or challenge yields null, never an invented country or a positive
# subscription claim. Only a single unambiguous country code is accepted.
custom_lookup() {
  local family=$1 id=$2 response raw token
  case "$id" in
    Google)
      response=$(body "$family" 'https://www.google.com/')
      # Locale is not necessarily country; keep the label explicit.
      raw=$(grep -oE '"[a-z]{2}[-_][A-Z]{2}"' <<<"$response" | sed -E 's/.*[-_]([A-Z]{2})"/\1/' | unique_code)
      ;;
    GoogleCaptcha)
      if ! request "$family" body 'https://www.google.com/search?q=cats' --header 'Accept-Language: en-US,en;q=0.9'; then return 1; fi
      if grep -qiE 'unusual traffic from|/sorry/index|unaddressed abuse' <<<"$RESPONSE_BODY"; then
        printf 'Detected'
      elif [[ $RESPONSE_STATUS == 2* && -n $RESPONSE_BODY ]]; then
        printf 'Not detected'
      else
        printf 'HTTP %s' "$RESPONSE_STATUS"
      fi
      return ;;
    YouTube)
      response=$(body "$family" 'https://www.youtube.com/')
      raw=$(grep -oE '"countryCode":"[A-Z]{2}"' <<<"$response" | cut -d'"' -f4 | unique_code)
      ;;
    YouTubePremium|YouTubeMusic)
      if [[ $id == YouTubePremium ]]; then
        response=$(body "$family" 'https://www.youtube.com/premium' --header 'Accept-Language: en-US,en;q=0.9')
        if grep -qiF 'YouTube Premium is not available in your country' <<<"$response"; then printf 'Restricted'; else printf 'Unconfirmed'; fi
      else
        response=$(body "$family" 'https://music.youtube.com/' --header 'Accept-Language: en-US,en;q=0.9')
        if grep -qiF 'YouTube Music is not available in your area' <<<"$response"; then printf 'Restricted'; else printf 'Unconfirmed'; fi
      fi
      return ;;
    Twitch)
      response=$(body "$family" 'https://gql.twitch.tv/gql' --header 'Client-Id: kimne78kx3ncx6brgo4mv6wki5h1ko' --header 'Content-Type: application/json' --data '[{"operationName":"VerifyEmail_CurrentUser","variables":{},"extensions":{"persistedQuery":{"version":1,"sha256Hash":"f9e7dcdf7e99c314c82d8f7f725fab5f99d1df3d7359b53c9ae122deec590198"}}}]')
      raw=$(json_field "$response" '.[0].data.requestInfo.countryCode') ;;
    ChatGPT)
      response=$(body "$family" 'https://ab.chatgpt.com/v1/initialize' --request POST --header 'Statsig-Api-Key: client-zUdXdSTygXJdzoE0sWTkP8GKTVsUMF2IRM7ShVO2JAG')
      raw=$(json_field "$response" '.derived_fields.country') ;;
    Netflix)
      response=$(body "$family" 'https://api.fast.com/netflix/speedtest/v2?https=true&token=YXNkZmFzZGxmbnNkYWZoYXNkZmhrYWxm&urlCount=1')
      raw=$(json_field "$response" '.client.location.country') ;;
    Spotify)
      response=$(body "$family" 'https://accounts.spotify.com/status')
      raw=$(grep -oE '"geoLocationCountryCode":"[A-Z]{2}"' <<<"$response" | cut -d'"' -f4 | unique_code) ;;
    SpotifySignup)
      response=$(body "$family" 'https://spclient.wg.spotify.com/signup/public/v1/account/?validate=1&key=142b583129b2df829de3656f9eb484e6' --header 'X-Client-Id: 9a8d2f0ce77a4e248bb71fefcb557637')
      raw=$(jq -r 'if .status == 120 or .status == 320 or .is_country_launched == false then "Restricted" elif .is_country_launched == true then "Country launched" else "" end' <<<"$response" 2>/dev/null)
      printf '%s' "$raw"
      return ;;
    Deezer)
      response=$(body "$family" 'https://www.deezer.com/en/offers')
      raw=$(grep -oE "'country': *'[A-Z]{2}'" <<<"$response" | cut -d"'" -f4 | unique_code) ;;
    Reddit)
      response=$(body "$family" 'https://www.reddit.com/auth/v2/oauth/access-token/loid' --user-agent 'Reddit/Version 2025.29.0/Build 2529021/Android 13' --header 'Authorization: Basic b2hYcG9xclpZdWIxa2c6' --header 'Content-Type: application/json' --data '{"scopes":["email"]}')
      token=$(json_field "$response" '.access_token')
      [[ -n $token && $token =~ ^[A-Za-z0-9._~+/-]+=*$ ]] || return 1
      response=$(body "$family" 'https://gql-fed.reddit.com' --user-agent 'Reddit/Version 2025.29.0/Build 2529021/Android 13' --header "Authorization: Bearer $token" --header 'Content-Type: application/json' --data '{"operationName":"UserLocation","variables":{},"extensions":{"persistedQuery":{"version":1,"sha256Hash":"f07de258c54537e24d7856080f662c1b1268210251e5789c8c08f20d76cc8ab2"}}}')
      raw=$(json_field "$response" '.data.userLocation.countryCode') ;;
    RedditGuest)
      http_probe "$family" 'https://www.reddit.com/'
      return ;;
    Prime)
      response=$(body "$family" 'https://www.primevideo.com/' --location --max-redirs 3)
      if grep -qiE '"isServiceRestricted"[[:space:]]*:[[:space:]]*true' <<<"$response"; then
        printf 'Restricted'; return
      fi
      raw=$(grep -oE '"currentTerritory"[[:space:]]*:[[:space:]]*"[A-Z]{2}"' <<<"$response" | cut -d'"' -f4 | unique_code) ;;
    Apple)
      raw=$(body "$family" 'https://gspe1-ssl.ls.apple.com/pep/gcc') ;;
    Steam)
      if request "$family" headers 'https://store.steampowered.com/' && [[ $RESPONSE_STATUS == 2* || $RESPONSE_STATUS == 3* ]]; then
        raw=$(grep -oiE 'steamCountry=[A-Z]{2}(%7C|%7c|;|\|)' <<<"$RESPONSE_BODY" | cut -c14-15 | unique_code)
      fi
      ;;
    PlayStation)
      if request "$family" headers 'https://www.playstation.com/' && [[ $RESPONSE_STATUS == 2* || $RESPONSE_STATUS == 3* ]]; then
        raw=$(grep -iE '^set-cookie:[[:space:]]*country=[A-Z]{2}([;[:space:]]|$)' <<<"$RESPONSE_BODY" | sed -nE 's/.*country=([a-zA-Z]{2}).*/\1/ip' | unique_code)
      fi
      ;;
    TikTok)
      response=$(body "$family" 'https://www.tiktok.com/api/v1/web-cookie-privacy/config?appId=1988')
      raw=$(json_field "$response" '.body.appProps.region') ;;
    Ookla)
      response=$(body "$family" 'https://www.speedtest.net/api/js/config-sdk')
      raw=$(json_field "$response" '.location.countryCode') ;;
    JetBrains)
      response=$(body "$family" 'https://data.services.jetbrains.com/geo')
      raw=$(json_field "$response" '.code') ;;
    Bing)
      response=$(body "$family" 'https://www.bing.com/search?q=cats' --location --max-redirs 3)
      raw=$(grep -oE 'Region[[:space:]]*:[[:space:]]*"[A-Z]{2}"' <<<"$response" | cut -d'"' -f2 | unique_code)
      if [[ -z $raw || $raw == WW ]]; then
        response=$(body "$family" 'https://login.live.com/')
        raw=$(grep -oE '"sRequestCountry":"[A-Z]{2}"' <<<"$response" | cut -d'"' -f4 | unique_code)
      fi
      ;;
  esac
  country_code "$raw"
}

cdn_lookup() {
  local family=$1 id=$2 response raw
  case "$id" in
    CloudflarePOP)
      response=$(body "$family" 'https://www.cloudflare.com/cdn-cgi/trace')
      raw=$(sed -n 's/^colo=//p' <<<"$response")
      [[ $raw =~ ^[A-Z]{3}$ ]] && printf '%s' "$raw" ;;
    YouTubeCDN)
      response=$(body "$family" 'https://redirector.googlevideo.com/report_mapping?di=no')
      # Upstream IATA heuristic; do not infer country using an airport API.
      raw=$(awk 'NR==1 {print $3}' <<<"$response" | cut -d'-' -f2 | cut -c1-3)
      raw=${raw^^}
      [[ $raw =~ ^[A-Z]{3}$ ]] && printf '%s' "$raw" ;;
    NetflixCDN)
      response=$(body "$family" 'https://api.fast.com/netflix/speedtest/v2?https=true&token=YXNkZmFzZGxmbnNkYWZoYXNkZmhrYWxm&urlCount=1')
      raw=$(json_field "$response" '.targets[0].location.country')
      country_code "$raw" ;;
  esac
}

add_row() {
  local group=$1 name=$2 v4=$3 v6=$4 id=$5
  # JSON construction via jq prevents control/delimiter injection.
  ROWS+=("$(jq -cn --arg g "$group" --arg s "$name" --arg id "$id" --arg a "$v4" --arg b "$v6" '
    def n: if . == "" then null else . end;
    {group:$g,id:$id,service:$s,ipv4:($a|n),ipv6:($b|n)}')")
}

run_group() {
  local group=$1 id name family result v4 v6
  local -a ids=()
  case "$group" in
    primary) ids=("${GEO_IDS[@]}") ;;
    custom) ids=("${CUSTOM_IDS[@]}") ;;
    cdn) ids=("${CDN_IDS[@]}") ;;
    http) ids=("${HTTP_IDS[@]}") ;;
    *) return 1 ;;
  esac
  for id in "${ids[@]}"; do
    case "$group" in
      primary) name=${GEO_NAMES[$id]} ;;
      custom) name=${CUSTOM_NAMES[$id]} ;;
      cdn) name=${CDN_NAMES[$id]} ;;
      http) name=$id ;;
    esac
    v4=''; v6=''
    for family in "${RUN_FAMILIES[@]}"; do
      progress "[$group] $name / IPv$family"
      case "$group" in
        primary) result=$(geo_lookup "$family" "$id") ;;
        custom) result=$(custom_lookup "$family" "$id") ;;
        cdn) result=$(cdn_lookup "$family" "$id") ;;
        http) result=$(http_probe "$family" "${HTTP_URL[$id]}") ;;
      esac
      if [[ $family == 4 ]]; then v4=$result; else v6=$result; fi
    done
    add_row "$group" "$name" "$v4" "$v6" "$id"
  done
}

# Reputation results use typed JSON; a false flag is preserved and does not
# imply safety. Scores from different vendors are not averaged.
declare -a REP_IDS=(IPQUERY PROXYCHECK GREYNOISE)
declare -A REP_NAMES=(
  [IPQUERY]='IPQuery' [PROXYCHECK]='proxycheck.io v3'
  [GREYNOISE]='GreyNoise Community'
)
# Canonical address comparison for providers that rewrite IPv6 compression.
normalize_ip() {
  local input=$1 family=$2 part prefix suffix result='' missing=0
  local -a left=() right=() fields=()
  valid_ip "$input" "$family" || return 1
  if [[ $family == 4 ]]; then
    IFS=. read -ra fields <<<"$input"
    for part in "${fields[@]}"; do result+="$(printf '%d.' "$((10#$part))")"; done
    printf '%s' "${result%.}"
  else
    if [[ $input == *::* ]]; then
      prefix=${input%%::*}; suffix=${input#*::}
      IFS=: read -ra left <<<"$prefix"
      IFS=: read -ra right <<<"$suffix"
      missing=$((8-${#left[@]}-${#right[@]}))
      fields=("${left[@]}")
      while ((missing>0)); do fields+=(0); ((missing--)); done
      fields+=("${right[@]}")
    else
      IFS=: read -ra fields <<<"$input"
    fi
    for part in "${fields[@]}"; do result+="$(printf '%04x:' "$((16#$part))")"; done
    printf '%s' "${result%:}"
  fi
}
same_ip() {
  local a b
  a=$(normalize_ip "$1" "$3") || return 1
  b=$(normalize_ip "$2" "$3") || return 1
  [[ $a == "$b" ]]
}
# Only accept a single API key value; do not interpolate into logs, output,
# URLs in the process argument list, or the generated JSON.
valid_api_key() { [[ -n $1 && $1 != *$'\r'* && $1 != *$'\n'* ]]; }

rep_status() {
  local state=$1 http=${2:-0} rc=${3:-0} details=${4:-'null'}
  jq -cn --arg state "$state" --argjson http "$http" --argjson rc "$rc" --argjson data "$details" '
    {status:$state,
     http_status:(if $http==0 then null else $http end),
     curl_exit:(if $rc==0 then null else $rc end),
     details:$data}'
}
rep_http_status() {
  local http=$((10#${RESPONSE_STATUS:-000})) rc=${RESPONSE_RC:-0}
  if ((rc!=0)); then rep_status network_error "$http" "$rc"; return; fi
  case "$http" in
    401|403) rep_status auth_or_access_denied "$http" ;;
    402) rep_status plan_required "$http" ;;
    429) rep_status rate_limited "$http" ;;
    *) rep_status http_error "$http" ;;
  esac
}
# Read-only HTTPS queries for the detected public IP.
# Provider keys (if supplied) are received from environment variables; headers
# are read from stdin so secrets do not appear as curl command-line arguments.
reputation_lookup() {
  local family=$1 id=$2 ip key='' url http response_ip details state='ok' record
  local -a extra=()
  ip=$(get_ip "$family")
  [[ -n $ip ]] || { rep_status no_ip; return; }
  case "$id" in
    IPQUERY) url="https://api.ipquery.io/$ip" ;;
    PROXYCHECK)
      url="https://proxycheck.io/v3/$ip?tag=0"
      key=${PROXYCHECK_API_KEY:-}
      if [[ -n $key ]]; then
        valid_api_key "$key" || { rep_status invalid_key; return; }
        # proxycheck uses a query parameter; read it from stdin rather than
        # exposing it in argv. HTTPS, no redirects.
        request "$family" body "$url" --get --data-urlencode 'key@-' < <(printf '%s' "$key")
      else
        request "$family" body "$url"
      fi
      ;;
    GREYNOISE)
      [[ $family == 4 ]] || { rep_status unsupported_family; return; }
      url="https://api.greynoise.io/v3/community/$ip"
      key=${GREYNOISE_API_KEY:-}
      [[ -z $key ]] || extra=(key) ;;
    *) rep_status invalid_source; return ;;
  esac
  if [[ $id != PROXYCHECK ]]; then
    if [[ -n $key ]]; then
      valid_api_key "$key" || { rep_status invalid_key; return; }
      request "$family" body "$url" --header @- <<<"${extra[0]}: $key"
    else
      request "$family" body "$url"
    fi
  fi

  http=$((10#${RESPONSE_STATUS:-000}))
  # GreyNoise 404 can mean a valid IP was not found in its dataset.
  if [[ $id == GREYNOISE && $http == 404 && $RESPONSE_RC == 0 ]]; then
    response_ip=$(json_field "$RESPONSE_BODY" '.ip')
    if same_ip "$response_ip" "$ip" "$family" &&
       jq -e '.noise==false and .riot==false' <<<"$RESPONSE_BODY" >/dev/null 2>&1; then
      rep_status not_observed 404 0 '{"noise":false,"riot":false}'
      return
    fi
  fi
  if [[ $RESPONSE_RC != 0 || $http -lt 200 || $http -ge 300 ]]; then
    rep_http_status; return
  fi
  # Require a JSON object; HTTP 200 with an HTML challenge is not a result.
  jq -e 'type=="object"' <<<"$RESPONSE_BODY" >/dev/null 2>&1 ||
    { rep_status invalid_response "$http"; return; }

  local filter=''
  case "$id" in
    IPQUERY)
      response_ip=$(json_field "$RESPONSE_BODY" '.ip')
      filter='.risk | {vpn:(.is_vpn|boolean),proxy:(.is_proxy|boolean),tor:(.is_tor|boolean),
        hosting:(.is_datacenter|boolean),mobile:(.is_mobile|boolean),risk_score:(.risk_score|pct)}' ;;
    PROXYCHECK)
      local candidate
      response_ip=''
      if ! jq -e '.status=="ok" or .status=="warning"' <<<"$RESPONSE_BODY" >/dev/null 2>&1; then
        rep_status provider_error "$http"; return
      fi
      while IFS= read -r candidate; do
        if same_ip "$candidate" "$ip" "$family"; then response_ip=$candidate; break; fi
      done < <(jq -r 'keys[]' <<<"$RESPONSE_BODY")
      if jq -e '.status=="warning"' <<<"$RESPONSE_BODY" >/dev/null 2>&1; then state=ok_with_warning; fi
      [[ -n $response_ip ]] || { rep_status invalid_response "$http"; return; }
      # Select the exact returned address before applying the output schema.
      record=$(jq -c --arg ip "$response_ip" '.[$ip]' <<<"$RESPONSE_BODY")
      filter='{vpn:(.detections.vpn|boolean),proxy:(.detections.proxy|boolean),tor:(.detections.tor|boolean),
        hosting:(.detections.hosting|boolean),anonymous:(.detections.anonymous|boolean),
        scraper:(.detections.scraper|boolean),compromised:(.detections.compromised|boolean),
        risk_score:(.detections.risk|pct),confidence_score:(.detections.confidence|pct),
        network_type:(.network.type|txt),attack_events:(.attack_history |
          if type=="object" and all(.[]; type=="number" and .>=0 and floor==.) then ([.[]]|add // 0) else null end),
        last_seen:(.detections.last_seen|txt)}' ;;
    GREYNOISE)
      response_ip=$(json_field "$RESPONSE_BODY" '.ip')
      filter='{noise:(.noise|boolean),riot:(.riot|boolean),
        classification:(.classification|if .=="benign" or .=="malicious" or .=="unknown" then . else null end),
        last_seen:(.last_seen|txt)}' ;;
  esac

  same_ip "$response_ip" "$ip" "$family" || { rep_status invalid_response "$http"; return; }
  [[ $id == PROXYCHECK ]] || record=$RESPONSE_BODY
  details=$(jq -ce '
    def boolean: if type=="boolean" then . else null end;
    def pct: if type=="number" and .>=0 and .<=100 and floor==. then . else null end;
    def txt: if type=="string" and length>0 then .[0:160] else null end;
    '"$filter"' | select(type=="object")' <<<"$record" 2>/dev/null) ||
      { rep_status invalid_response "$http"; return; }
  if ! jq -e 'any(.[]; .!=null)' <<<"$details" >/dev/null 2>&1; then
    rep_status no_data "$http"; return
  fi
  rep_status "$state" "$http" 0 "$details"
}

run_reputation() {
  local id family r v4 v6
  for id in "${REP_IDS[@]}"; do
    v4=null; v6=null
    for family in "${RUN_FAMILIES[@]}"; do
      progress "[reputation] ${REP_NAMES[$id]} / IPv$family"
      r=$(reputation_lookup "$family" "$id")
      # Preserve a valid structured status even if a parser unexpectedly fails.
      if ! jq -e 'type=="object" and (.status|type=="string")' <<<"$r" >/dev/null 2>&1; then
        r=$(rep_status invalid_response)
      fi
      if [[ $family == 4 ]]; then v4=$r; else v6=$r; fi
    done
    ROWS+=("$(jq -cn --arg id "$id" --arg service "${REP_NAMES[$id]}" --argjson v4 "$v4" --argjson v6 "$v6" '
      {group:"reputation",id:$id,service:$service,ipv4:$v4,ipv6:$v6}')")
  done
}

print_reputation() {
  local json=$1 family
  printf '\nIP reputation (provider reports, not a universal trust score)\n'
  for family in "${RUN_FAMILIES[@]}"; do
    printf '\nIPv%s\n' "$family"
    jq -r --arg f "$family" '
      def safe: tostring | gsub("[\u0000-\u001f\u007f]"; " ");
      def display:
        if .==null then "N/A"
        elif type=="boolean" then (if . then "yes" else "no" end)
        else safe end;
      .results.reputation[] | .service as $name | .["ipv"+$f] as $r |
      if $r==null then empty
      else
        ($name+" ["+($r.status|safe)+
          (if $r.http_status!=null then ", HTTP "+($r.http_status|tostring) else "" end)+
          (if $r.curl_exit!=null then ", curl "+($r.curl_exit|tostring) else "" end)+"]"),
        (if $r.details==null then empty else
          ($r.details | to_entries[] | "  "+.key+": "+(.value|display))
        end)
      end' <<<"$json"
  done
  printf '\nVPN/proxy/Tor/hosting flags describe network usage, not proof of abuse.\n'
  printf 'Scores have different vendor meanings. Zero, false, and not_observed do not prove a clean IP.\n'
  printf 'rate_limited = quota reached (no retry).\n'
}

make_json() {
  local json
  json=$(printf '%s\n' "${ROWS[@]}" | jq -s \
    --arg a "$EXTERNAL_IPV4" --arg b "$EXTERNAL_IPV6" \
    --argjson asn4 "$ASN4" --argjson asn6 "$ASN6" --argjson version "$VERSION" '
    def n: if .=="" then null else . end;
    def grp($g): [.[] | select(.group==$g) | del(.group)];
    {version:$version, ipv4:($a|n), ipv6:($b|n),
      asn_ipv4:$asn4, asn_ipv6:$asn6,
      results:{primary:grp("primary"),custom:grp("custom"),cdn:grp("cdn"),http:grp("http"),reputation:grp("reputation")}}')
  printf '%s\n' "$json"
}

print_ip() {
  local family=$1 value=$2
  [[ -n $value ]] || return 0
  if ! $SHOW_IP; then
    if [[ $family == 4 ]]; then value="${value%.*.*}.*.*"; else value="${value%%:*}:…"; fi
  fi
  printf 'IPv%s: %s\n' "$family" "$value"
}

print_text() {
  local json=$1 group title label v4 v6 family
  printf 'IPRegion Extended v%s\n\n' "$VERSION"
  print_ip 4 "$EXTERNAL_IPV4"
  print_ip 6 "$EXTERNAL_IPV6"
  for family in 4 6; do
    local asn
    asn=$(jq -r --arg f "$family" '.["asn_ipv"+$f] | if .==null then empty else "AS"+(.number|tostring)+" "+(.organization // "") end' <<<"$json")
    [[ -n $asn ]] && printf 'ASN IPv%s: %s\n' "$family" "$asn"
  done
  for group in primary custom cdn http; do
    [[ $GROUP == all || $GROUP == "$group" ]] || continue
    case "$group" in
      primary) title='GeoIP sources (country codes)' ;;
      custom) title='Service-specific country hints and restriction checks' ;;
      cdn) title='CDN edge locations (not client geolocation)' ;;
      http) title='HTTPS reachability (first response, not regional entitlement)' ;;
    esac
    printf '\n%s\n' "$title"
    printf '%-44s' 'Service'
    for family in "${RUN_FAMILIES[@]}"; do printf ' | %-25s' "IPv$family"; done
    printf '\n'
    jq -r --arg g "$group" '.results[$g][] | [.service,(.ipv4 // "N/A"),(.ipv6 // "N/A")] | @tsv' <<<"$json" |
      while IFS=$'\t' read -r label v4 v6; do
        printf '%-44s' "$label"
        for family in "${RUN_FAMILIES[@]}"; do
          if [[ $family == 4 ]]; then printf ' | %-25s' "$v4"; else printf ' | %-25s' "$v6"; fi
        done
        printf '\n'
      done
  done
  if [[ $GROUP == all || $GROUP == primary ]]; then
    printf '\nGeoIP source counts (excluding RIPE registration; not a probability):\n'
    for family in "${RUN_FAMILIES[@]}"; do
      printf 'IPv%s:\n' "$family"
      jq -r --arg f "$family" '[.results.primary[] | select(.id!="RIPE") | .["ipv"+$f] | select(.!=null)] | group_by(.) | sort_by(-length) | .[] | "\(.[0])\t\(length)"' <<<"$json" |
        while IFS=$'\t' read -r label v4; do
          printf '  %-3s %-24s %s\n' "$label" "${COUNTRY_NAMES[$label]:-Unknown}" "$v4"
        done
    done
  fi
  if [[ $GROUP == all || $GROUP == reputation ]]; then print_reputation "$json"; fi
  printf '\nN/A or Unconfirmed = no reliable evidence. HTTP 401/403/429 is a response, not region proof.\n'
}

main() {
  parse_args "$@"
  local dep family json
  for dep in curl jq grep sed awk cut; do
    command -v "$dep" >/dev/null 2>&1 || die "Missing dependency: $dep (Ubuntu: sudo apt install curl jq)"
  done
  # Avoid Bash locale parsing surprises and honor explicit family/transport.
  if [[ $ONLY != 6 ]]; then
    log 'Discovering external IPv4'
    EXTERNAL_IPV4=$(discover_ip 4)
    if [[ -n $EXTERNAL_IPV4 || $ONLY == 4 || $GROUP == http ]]; then RUN_FAMILIES+=(4); fi
  fi
  if [[ $ONLY != 4 ]]; then
    log 'Discovering external IPv6'
    EXTERNAL_IPV6=$(discover_ip 6)
    if [[ -n $EXTERNAL_IPV6 || $ONLY == 6 ]]; then RUN_FAMILIES+=(6); fi
  fi
  if (("${#RUN_FAMILIES[@]}" == 0)); then
    printf 'Warning: no external IPv4/IPv6 confirmed; probing IPv4 endpoints for diagnostics.\n' >&2
    RUN_FAMILIES=(4)
  elif [[ -z $EXTERNAL_IPV4 && -z $EXTERNAL_IPV6 ]]; then
    printf 'Warning: no external IP confirmed; country lookups may be unavailable.\n' >&2
  fi
  [[ -n $EXTERNAL_IPV4 ]] && ASN4=$(get_asn 4)
  [[ -n $EXTERNAL_IPV6 ]] && ASN6=$(get_asn 6)
  local group
  for group in primary custom cdn http; do
    if [[ $GROUP == all || $GROUP == "$group" ]]; then run_group "$group"; fi
  done
  if [[ $GROUP == all || $GROUP == reputation ]]; then run_reputation; fi
  if ! $VERBOSE && ! $JSON && [[ -t 2 ]]; then printf '\r%90s\r' '' >&2; fi
  json=$(make_json) || die 'JSON construction failed'
  if $JSON; then printf '%s\n' "$json"; else print_text "$json"; fi
  # No confirmed public egress address is an actionable diagnostic failure.
  [[ -n $EXTERNAL_IPV4 || -n $EXTERNAL_IPV6 ]]
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
