#!/bin/bash

# Generate browser bookmarks HTML file for RPi services
# The HTML file can be imported into any browser (Firefox, Chrome, etc.)

# Get the local IP address of the RPi
LOCAL_IP=$(ip route get 1.1.1.1 2>/dev/null | awk '{print $7; exit}')

if [ -z "$LOCAL_IP" ]; then
    echo "Error: Could not detect local IP address"
    exit 1
fi

echo "Detected local IP: $LOCAL_IP"

# Output file
OUTPUT_FILE="rpi_services_bookmarks.html"

# Generate the bookmarks HTML file
cat > "$OUTPUT_FILE" << EOF
<!DOCTYPE NETSCAPE-Bookmark-file-1>
<!-- This is an automatically generated file.
     It will be read and overwritten.
     DO NOT EDIT! -->
<META HTTP-EQUIV="Content-Type" CONTENT="text/html; charset=UTF-8">
<TITLE>Bookmarks</TITLE>
<H1>Bookmarks</H1>
<DL><p>
    <DT><H3 ADD_DATE="$(date +%s)" LAST_MODIFIED="$(date +%s)">rpi_services</H3>
    <DL><p>
        <DT><A HREF="http://${LOCAL_IP}:8096" ADD_DATE="$(date +%s)">Jellyfin</A>
        <DT><A HREF="http://${LOCAL_IP}:8989" ADD_DATE="$(date +%s)">Sonarr</A>
        <DT><A HREF="http://${LOCAL_IP}:7878" ADD_DATE="$(date +%s)">Radarr</A>
        <DT><A HREF="http://${LOCAL_IP}:9000" ADD_DATE="$(date +%s)">Portainer</A>
        <DT><A HREF="http://${LOCAL_IP}/admin" ADD_DATE="$(date +%s)">Pi-hole</A>
        <DT><A HREF="http://${LOCAL_IP}:8112" ADD_DATE="$(date +%s)">Deluge</A>
    </DL><p>
</DL><p>
EOF

echo "Bookmarks file created: $OUTPUT_FILE"
echo ""
echo "To import into your browser:"
echo "  Firefox: Bookmarks > Manage Bookmarks > Import and Backup > Import Bookmarks from HTML"
echo "  Chrome:  Bookmarks > Bookmark Manager > ⋮ > Import Bookmarks"
echo ""
echo "Services included:"
echo "  - Jellyfin:   http://${LOCAL_IP}:8096"
echo "  - Sonarr:     http://${LOCAL_IP}:8989"
echo "  - Radarr:     http://${LOCAL_IP}:7878"
echo "  - Portainer:  http://${LOCAL_IP}:9000"
echo "  - Pi-hole:    http://${LOCAL_IP}/admin"
echo "  - Deluge:     http://${LOCAL_IP}:8112"
