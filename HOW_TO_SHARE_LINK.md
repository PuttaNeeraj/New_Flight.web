# HOW TO SHARE FLIGHT ANOMALY RADAR VIA A LINK
### Complete Guide: Local Wi-Fi Sharing, Worldwide Public Tunnel, and 24/7 Cloud Hosting

---

## 1. Why Did "BACKEND OFFLINE" Appear? (Don't Worry, Nothing is Lost!)

When you saw the message **"BACKEND OFFLINE Cannot connect to Python backend at http://127.0.0.1:8000"**:

- **Your code is 100% safe and nothing is broken!**
- The web page you see in Chrome is the frontend. In order to receive flight coordinates and run anomaly calculations, **the Python backend server must be actively running**.
- When you shut down or restart your computer, or close the terminal window, Python stops running.
- **To fix it instantly:** Simply go to your folder on Desktop (`Desktop\new FLIGHT web\flight-anomaly-radar-1`) and double-click **`start.bat`**!
- Once `start.bat` is running, refresh Chrome, and your dashboard will immediately turn green/blue and track live flights.

---

## 2. Method 1: Share Over Local Wi-Fi or Mobile Hotspot (Instant)

If your selection committee, friends, or teachers are in the same room or connected to the same Wi-Fi (or your phone's hotspot):

1. Double-click **`start.bat`**.
2. Look at the text in the black console window. It will show:
   ```
   ====================================================================
     RADAR SYSTEM RUNNING NOMINALLY
   ====================================================================
   - Your Local Link:    http://127.0.0.1:8000
   - Share Link (Wi-Fi): http://10.176.227.229:8000
   ```
3. Copy the **Share Link (Wi-Fi)** (e.g. `http://10.176.227.229:8000`).
4. Anyone connected to the same Wi-Fi or mobile hotspot can type that exact link into their phone or laptop browser and use your Flight Anomaly Radar!

---

## 3. Method 2: Worldwide Public HTTPS Link (Instant & Free)

If you want to send a link on **WhatsApp** or **Email** to someone who is at their home, on mobile 4G/5G data, or anywhere in the world:

1. Double-click **`share_public_link.bat`** in your project folder.
2. The script will automatically start your backend (if not already running) and create a secure public tunnel using Windows' built-in OpenSSH.
3. In the window, you will see a public link ending in `.pinggy.link`:
   ```
   https://ran-xyz-123.a.pinggy.link
   ```
4. **Copy that link and share it!** Anyone who clicks it can immediately access your live interactive Flight Anomaly Radar from anywhere in the world.
5. Keep that window open while you want people to access it. When you are done, press `Ctrl+C` to close the tunnel.

---

## 4. Method 3: Permanent 24/7 Cloud Hosting (Free on Render.com)

If you want a link that stays online 24/7 forever (even when your laptop is turned off):

1. Create a free account at [https://render.com](https://render.com).
2. Create a free repository on [GitHub](https://github.com) and push your `flight-anomaly-radar-1` folder to it.
3. On Render, click **"New +"** $\to$ **"Web Service"** and select your GitHub repository.
4. Render will automatically detect the **`render.yaml`** configuration file already included in your project!
5. Click **"Deploy"**.
6. In about 2 minutes, Render will give you a permanent free link like:
   `https://flight-anomaly-radar.onrender.com`
