const { app, BrowserWindow, Menu, shell, session } = require('electron');
const path = require('path');
const fs = require('fs');

app.whenReady().then(() => {
  Menu.setApplicationMenu(null);
  let montages = path.join(path.dirname(process.execPath), 'Montages');
  try { fs.mkdirSync(montages, { recursive: true }); } catch (e) { montages = app.getPath('videos'); }
  session.defaultSession.on('will-download', (e, item) => {
    item.setSaveDialogOptions({ title: 'Сохранить мувик', defaultPath: path.join(montages, item.getFilename()) });
  });
  const win = new BrowserWindow({
    width: 1280, height: 900, minWidth: 800, minHeight: 600,
    title: 'KillCut', backgroundColor: '#1a1d24', autoHideMenuBar: true
  });
  win.loadFile(path.join(__dirname, 'killcut.html'));
  win.webContents.setWindowOpenHandler(({ url }) => { shell.openExternal(url); return { action: 'deny' }; });
  win.webContents.on('will-navigate', (e, url) => {
    if (!url.startsWith('file:')) { e.preventDefault(); shell.openExternal(url); }
  });
});
app.on('window-all-closed', () => app.quit());
