const { app, BrowserWindow, Menu, shell, session, ipcMain, dialog } = require('electron');
const path = require('path');
const fs = require('fs');

const base = path.dirname(process.execPath);
const dirs = { music: path.join(base, 'Музыка'), montages: path.join(base, 'Montages'), fx: path.join(base, 'Эффекты') };
function ensure(d) { try { fs.mkdirSync(d, { recursive: true }); return d; } catch (e) { return null; } }
const isVideo = f => /\.(mp4|webm|mov|mkv)$/i.test(f);
let win = null, watcher = null;
const seen = new Set();

ipcMain.handle('music:list', () => {
  ensure(dirs.music);
  try { return fs.readdirSync(dirs.music).filter(f => /\.(mp3|wav|ogg|m4a|flac|aac)$/i.test(f)).map(f => ({ name: f, path: path.join(dirs.music, f) })); }
  catch (e) { return []; }
});
ipcMain.handle('fx:list', () => {
  ensure(dirs.fx);
  try { return fs.readdirSync(dirs.fx).filter(f => /\.(js|json)$/i.test(f)).map(f => ({ name: f, code: fs.readFileSync(path.join(dirs.fx, f), 'utf8') })); }
  catch (e) { return []; }
});
ipcMain.handle('music:open', () => { ensure(dirs.music); return shell.openPath(dirs.music); });
ipcMain.handle('file:read', (e, p) => fs.promises.readFile(p));
ipcMain.handle('file:save', async (e, name, buf) => {
  ensure(dirs.montages);
  const p = path.join(dirs.montages, String(name).replace(/[\\/:*?"<>|]/g, '_'));
  await fs.promises.writeFile(p, Buffer.from(buf));
  return p;
});
ipcMain.handle('rec:pick', async () => {
  const r = await dialog.showOpenDialog(win, { properties: ['openDirectory'] });
  return r.canceled ? null : r.filePaths[0];
});
ipcMain.handle('rec:list', (e, d) => {
  try {
    return fs.readdirSync(d).filter(isVideo).map(f => { const p = path.join(d, f); return { p, t: fs.statSync(p).mtimeMs }; })
      .sort((a, b) => b.t - a.t).map(x => x.p);
  } catch (err) { return []; }
});
ipcMain.handle('rec:watch', (e, d) => {
  if (watcher) watcher.close();
  try { fs.readdirSync(d).forEach(f => seen.add(path.join(d, f))); } catch (err) {}
  watcher = fs.watch(d, (ev, f) => {
    if (!f || !isVideo(f)) return;
    const p = path.join(d, f);
    if (seen.has(p)) return;
    seen.add(p);
    let last = -1;
    const iv = setInterval(() => {              // ждём, пока запись допишется на диск
      let s = -2;
      try { s = fs.statSync(p).size; } catch (err) { clearInterval(iv); return; }
      if (s === last && s > 0) { clearInterval(iv); win && win.webContents.send('rec:new', p); }
      last = s;
    }, 3000);
  });
});

app.whenReady().then(() => {
  Menu.setApplicationMenu(null);
  ensure(dirs.montages); ensure(dirs.music); ensure(dirs.fx);
  session.defaultSession.on('will-download', (e, item) => {
    item.setSaveDialogOptions({ title: 'Сохранить мувик', defaultPath: path.join(dirs.montages, item.getFilename()) });
  });
  win = new BrowserWindow({
    width: 1280, height: 900, minWidth: 900, minHeight: 600,
    title: 'KillCut', backgroundColor: '#1a1d24', autoHideMenuBar: true,
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true }
  });
  win.loadFile(path.join(__dirname, 'killcut.html'));
  win.webContents.setWindowOpenHandler(({ url }) => { shell.openExternal(url); return { action: 'deny' }; });
  win.webContents.on('will-navigate', (e, url) => {
    if (!url.startsWith('file:')) { e.preventDefault(); shell.openExternal(url); }
  });
});
app.on('window-all-closed', () => app.quit());
