// Folders of the computer for lib/data/folder_web.dart. The browser gives out
// a handle for a chosen folder, which only IndexedDB can keep.
window.folders = (() => {
  const mode = { mode: 'readwrite' };
  const db = new Promise((resolve, reject) => {
    const open = indexedDB.open('folders');
    open.onupgradeneeded = () => open.result.createObjectStore('handles');
    open.onsuccess = () => resolve(open.result);
    open.onerror = () => reject(open.error);
  });

  const handles = async (access, run) => {
    const store = (await db).transaction('handles', access).objectStore('handles');
    return new Promise((resolve, reject) => {
      const request = run(store);
      request.onsuccess = () => resolve(request.result);
      request.onerror = () => reject(request.error);
    });
  };
  const get = (id) => handles('readonly', (s) => s.get(id));

  // The folder that holds "device/file", and the name of the file.
  const locate = async (id, path, options) => {
    const parts = path.split('/'), name = parts.pop();
    let folder = await get(id);
    for (const p of parts) folder = await folder.getDirectoryHandle(p, options);
    return [folder, name];
  };

  const file = async (id, path) => {
    const [folder, name] = await locate(id, path);
    return (await folder.getFileHandle(name)).getFile();
  };

  return {
    supported: 'showDirectoryPicker' in window,

    async choose() {
      let folder;
      try {
        folder = await window.showDirectoryPicker(mode);
      } catch (e) {
        if (e.name === 'AbortError') return null;
        throw e;
      }
      // Two different folders may have the same name.
      let id = folder.name;
      for (let n = 2; ; n++) {
        const known = await get(id);
        if (!known || (await known.isSameEntry(folder))) break;
        id = `${folder.name} (${n})`;
      }
      await handles('readwrite', (s) => s.put(folder, id));
      return id;
    },

    async ready(id) {
      const folder = await get(id);
      if (!folder || (await folder.queryPermission(mode)) !== 'granted') {
        return false;
      }
      try {
        await folder.keys().next();
        return true;
      } catch {
        return false; // moved or deleted
      }
    },

    // Only works shortly after a tap.
    async regain(id) {
      const folder = await get(id);
      if (folder && (await folder.queryPermission(mode)) === 'prompt') {
        await folder.requestPermission(mode);
      }
    },

    async list(id, sub, kind) {
      const names = [];
      try {
        const [folder] = await locate(id, sub ? `${sub}/` : '');
        for await (const [name, entry] of folder.entries()) {
          if (entry.kind === kind) names.push(name);
        }
      } catch (e) {
        if (e.name !== 'NotFoundError') throw e;
      }
      return names;
    },

    read: async (id, path) => (await file(id, path)).text(),
    bytes: async (id, path) => (await file(id, path)).arrayBuffer(),
    modified: async (id, path) => (await file(id, path)).lastModified,

    // The browser writes a copy and swaps it in when it is closed.
    async write(id, path, text) {
      const [folder, name] = await locate(id, path, { create: true });
      const file = await folder.getFileHandle(name, { create: true });
      const out = await file.createWritable();
      await out.write(text);
      await out.close();
    },

    async remove(id, path) {
      const [folder, name] = await locate(id, path);
      await folder.removeEntry(name);
    },
  };
})();
