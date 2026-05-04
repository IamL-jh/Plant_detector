# Quick Start Guide

## ⭐ RECOMMENDED: Docker (Easiest!)

No Python installation needed. Just Docker.

```bash
cd c:\Users\liamk\Liamuni\6to-semestre\AppsAdv\ProyectoPlantas
docker-compose up
```

That's it! Server runs on `http://localhost:5000`

For full Docker guide, see [DOCKER.md](DOCKER.md)

---

## Option 1: Android Emulator (with Docker)

1. **Start server:**
   ```bash
   docker-compose up
   ```

2. **Run Flutter app (in another terminal):**
   ```bash
   flutter run
   ```

✅ Works out-of-the-box with `http://10.0.2.2:5000`

---

## Option 2: Physical Device (with Docker)

1. **Find your laptop IP:**
   - Open PowerShell
   - Run: `ipconfig`
   - Look for "IPv4 Address" (e.g., `192.168.1.100`)

2. **Update Flutter config:**
   - Open: `lib/services/classifier_service.dart`
   - Find: `static const String serverUrl = 'http://10.0.2.2:5000';`
   - Replace with: `static const String serverUrl = 'http://192.168.1.100:5000';`

3. **Ensure same WiFi:**
   - Phone and laptop on same network

4. **Start server:**
   ```bash
   docker-compose up
   ```

5. **Run app:**
   ```bash
   flutter run
   ```

---

## Alternative: Manual Python Setup

If you don't have Docker (not recommended):

```bash
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
python server.py
```

See [SERVER_SETUP.md](SERVER_SETUP.md) for details

---

## Check Server is Running

```bash
curl http://localhost:5000/health
```

Response: `{"status":"ok","message":"YOLOv8 Plant Detection Server is running"}`

---

## ⏳ First Run Takes 2-5 Minutes

This is normal - Docker is downloading the YOLOv8 model (~300MB)

✅ Subsequent runs will be instant (cached)

---

## Permissions

If app asks for camera/storage permissions:
- ✅ Allow all requested permissions

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `docker: command not found` | Install Docker Desktop |
| Port 5000 in use | See `DOCKER.md` troubleshooting |
| "Connection refused" | Is Docker container running? Check `docker ps` |
| "Connection timeout" | Phone & laptop on same WiFi? Check IP configuration |
| "Plant not detected" | Try clearer photo with better lighting |

---

## Next Steps

See specific guides:
- **Docker questions:** [DOCKER.md](DOCKER.md)
- **Manual Python setup:** [SERVER_SETUP.md](SERVER_SETUP.md)
- **Project info:** [README.md](README.md)

