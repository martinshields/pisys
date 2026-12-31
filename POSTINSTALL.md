# Post-Installation Setup Guide

This guide walks you through configuring your media server stack after running the initial setup. All services should be running via Docker Compose before starting this guide.

## Table of Contents
1. [Access URLs](#access-urls)
2. [Deluge Setup](#1-deluge-setup)
3. [HolyArrs Setup](#2-holyarrs-setup)
4. [Jellyfin Setup](#3-jellyfin-setup)
5. [Testing the Setup](#4-testing-the-setup)

---

## Access URLs

After starting the Docker stack, access your services at:

- **HolyArrs**: http://YOUR_IP:6262 (Movie and TV automation)
- **Deluge**: http://YOUR_IP:8112 (Torrent client)
- **Jellyfin**: http://YOUR_IP:8096 (Media server)
- **Pi-hole**: http://YOUR_IP/admin (DNS/Ad-blocker)

Replace `YOUR_IP` with your Raspberry Pi's IP address.

**Do this first:** open HolyArrs and create the owner account. There is no default password, and the first visitor becomes the owner.

---

## 1. Deluge Setup

### Initial Configuration

1. Navigate to **http://YOUR_IP:8112**
2. Default password: `deluge`
3. **Change the password immediately**:
   - Go to **Preferences** → **Interface**
   - Set a new password
   - Click **OK**

### Configure Downloads

1. Go to **Preferences** → **Downloads**
2. Set **Download to**: `/data/downloads/torrents` (`/data` is `/mnt/storage` on the Pi)
3. Enable **Move completed to**: `/data/downloads/torrents/complete` (optional)
4. Click **Apply**

### Enable Label Plugin (Required for HolyArrs)

1. Go to **Preferences** → **Plugins**
2. Enable **Label** plugin
3. Click **OK**
4. Restart Deluge if prompted

### Attach the Web UI to Its Daemon

HolyArrs talks to Deluge through its Web UI, which must be connected to the Deluge daemon. To make that survive restarts:

1. Stop Deluge: `cd /opt/media-docker && docker compose stop deluge`
2. Copy the long ID of the `127.0.0.1` host from `deluge-config/hostlist.conf`
3. In `deluge-config/web.conf`, set `"default_daemon"` to that ID
4. Start Deluge: `docker compose start deluge`

---

## 2. HolyArrs Setup

HolyArrs finds, downloads and organizes movies and TV shows. It replaces Sonarr, Radarr and Prowlarr. Full docs: https://docs.holyarrs.com

### First Run

1. Navigate to **http://YOUR_IP:6262** and create the owner account
2. **Parts**: choose **Start fresh** and turn on movies and TV shows, or **Import from my apps** to bring titles over from Sonarr and Radarr
3. **Folders**:
   - Movies: `/data/medialibrary/movies`
   - TV shows: `/data/medialibrary/tv`

Library folders can't sit inside each other, so don't use `/data/medialibrary` itself.

### Connect Deluge

1. Go to **Settings** → **Downloaders** → **Add a Downloader**
2. Configure:
   - **Which app**: Deluge
   - **Address**: `http://localhost:8112` (HolyArrs and Deluge share gluetun's network)
   - **Password**: Your Deluge Web UI password (no username)
   - **Reach the local network**: On
3. Click **Save**, then **Test**. It should say **Working**

### Add Indexers

1. Go to **Settings** → **Indexers**
2. Add the built-in sites you want. These need no account:
   - **Knaben**, **The Pirate Bay**, **LimeTorrents** - Movies & TV
   - **EZTV** - TV shows
   - **YTS** - Movies

**1337x** is also built in, but its bot check blocked HolyArrs when this was set up.

### Recommended Settings

- **Nightly search**: every night HolyArrs searches for up to 20 missing titles, including old episodes. To only pick up new releases, set **Titles to search each night** to `0` and turn off **Search for missing episodes too**
- **Extra import folders** (Settings → Folders): add `/data/downloads/torrents` so you can import files by hand
- **Master key** (Settings → Backups → **Download key kit**): keep a copy somewhere safe. Backups don't include it

### Updating HolyArrs

The version is pinned in `docker-compose.yaml`, so Watchtower doesn't update it. To update, change the image tag and run `docker compose up -d`.

---

## 3. Jellyfin Setup

### Initial Setup

1. Navigate to **http://YOUR_IP:8096**
2. Complete the initial setup wizard:
   - Set your language
   - Create an admin account
   - **Important**: Remember this username and password!

### Add Media Libraries

#### Add TV Shows Library

1. From the dashboard, click **Add Media Library**
2. Select **Content type**: `Shows`
3. Click **+** next to **Folders** and add: `/media/tv`
4. Configure library settings:
   - **Preferred metadata language**: English (or your preference)
   - **Country**: Your country
   - Enable **Automatically refresh metadata from the internet**
5. Click **OK**

#### Add Movies Library

1. Click **Add Media Library** again
2. Select **Content type**: `Movies`
3. Click **+** next to **Folders** and add: `/media/movies`
4. Configure library settings:
   - **Preferred metadata language**: English (or your preference)
   - **Country**: Your country
   - Enable **Automatically refresh metadata from the internet**
5. Click **OK**

### Scan Libraries

1. Go to **Dashboard** → **Libraries**
2. Click the **Scan All Libraries** button
3. Jellyfin will scan and organize your media with metadata, artwork, and descriptions

---

## 4. Testing the Setup

1. In **HolyArrs**, open **Search** and type a movie or show name
2. Open it and click **Add**
3. Check the **Library folder** and quality rules
4. Leave **Search when added** ticked and click **Add to Library**

**Monitor Progress:**
- Check **Downloads** in HolyArrs: the row goes from Queued to Downloading to Importing
- Check **Deluge** to see the torrent downloading
- Once complete, HolyArrs adds it to `/data/medialibrary/movies` or `/data/medialibrary/tv`
- **Jellyfin** will automatically detect and add it

To pick a release yourself, open the title and click **Choose a release**.

---

## Important: Proper Download Workflow

Always add movies and shows in HolyArrs, not directly in Deluge. HolyArrs only watches its own downloads, so anything added directly in Deluge stays in the downloads folder and never reaches Jellyfin.

### If You Already Downloaded Through Deluge

1. Add the movie or show in HolyArrs first
2. Open **Library** → **+** → **Import files by hand**
3. Pick the folder in `/data/downloads/torrents` and click **Scan**
4. Check the matches and choose **Copy or link** if the torrent is still seeding
5. Click **Import**

---

## Troubleshooting

### HolyArrs can't connect to Deluge
- Verify Deluge is running: `docker ps`
- Check the address is `http://localhost:8112` and the password is correct
- Check the **Label** plugin is on
- If the log says the Web UI is not attached to its daemon, see [Deluge Setup](#1-deluge-setup)

### HolyArrs and Deluge are both offline
- They lose their network if gluetun is recreated on its own, for example by Watchtower
- Fix: `docker compose rm -sf gluetun deluge holyarrs && docker compose up -d`

### Downloads not importing to media library
- Run the built-in check: `docker exec holyarrs /holyarrs doctor`
- Check folder permissions: `/mnt/storage/medialibrary` and `/mnt/storage/downloads` should be accessible
- Check logs: `docker logs holyarrs`

### Jellyfin not showing new media
- Trigger manual scan: **Dashboard** → **Libraries** → **Scan All Libraries**
- Check file permissions on media files
- Verify library folders are correct: `/media/tv` and `/media/movies`

### VPN Issues (Deluge not downloading)
- Check gluetun container is healthy: `docker ps`
- Verify VPN credentials in docker-compose.yaml
- Check gluetun logs: `docker logs gluetun`
- Test connection: `docker exec gluetun curl ifconfig.me` (should show VPN IP, not your real IP)

---

## Next Steps

### Automatic Monitoring

Titles with **Keep up to date** on are checked against new releases every 15 minutes. Use the **Calendar** to see what's coming.

### Notifications

Set up **Alerts** in HolyArrs settings (Discord, Telegram, ntfy, Pushover, email and others).

---

## Summary

Your media automation stack is now configured:

1. **HolyArrs** searches for movies and TV shows through the VPN
2. **Deluge** downloads torrents through the VPN
3. **HolyArrs** imports completed downloads to the media library
4. **Jellyfin** provides a beautiful interface to watch your media

Enjoy your automated media server! 🎬📺
