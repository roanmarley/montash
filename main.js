const { app, BrowserWindow, Menu, shell, session } = require('electron');
const path = require('path');
const fs = require('fs');

app.whenReady().then(() => {
  Menu.setApplicationMenu(null);
  const montages = path.join(process.env.LOCALAPPDATA || app.getPath('videos'), 'KillCut', 'Montages');
  fs.mkdirSync(montages, { recursive: true });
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
