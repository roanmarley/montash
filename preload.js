const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('kc', {
  isApp: true,
  music: () => ipcRenderer.invoke('music:list'),
  plugins: () => ipcRenderer.invoke('fx:list'),
  openMusic: () => ipcRenderer.invoke('music:open'),
  readFile: p => ipcRenderer.invoke('file:read', p),
  save: (name, buf) => ipcRenderer.invoke('file:save', name, buf),
  pickFolder: () => ipcRenderer.invoke('rec:pick'),
  listVideos: d => ipcRenderer.invoke('rec:list', d),
  watch: d => ipcRenderer.invoke('rec:watch', d),
  onNew: cb => ipcRenderer.on('rec:new', (e, p) => cb(p))
});
