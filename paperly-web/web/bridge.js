const el = id => document.getElementById(id);
const statusLine = text => el('status').textContent = text;
function warning(message) {
  el('notice').hidden = !message;
  el('notice').textContent = message;
}
const startup = setTimeout(() => warning('Still opening. If no page appears, check WebGPU or WebGL2 support and reload.'), 30000);
const tools = ['undo','redo','pen','erase','color','width','fit'];
function refresh(undo, redo, erase, color, width) {
  el('undo').disabled = !undo;
  el('redo').disabled = !redo;
  el('pen').setAttribute('aria-pressed', !erase);
  el('erase').setAttribute('aria-pressed', erase);
  el('color').ariaLabel = 'Change color, current ' + ['black','blue','red','green'][color];
  el('width').ariaLabel = 'Change width, current ' + width;
}

// Each URL fragment identifies a separate page. Keep the storage key fixed for
// this session so changing the URL cannot redirect a pending transaction.
const key = location.hash.slice(1) || 'first';
let db, committed, latest, writing = false;
function transaction(mode, run) {
  return new Promise((resolve,reject) => {
    const tx = db.transaction('ink',mode);
    let result;
    tx.oncomplete = () => resolve(result);
    tx.onabort = () => reject(tx.error || Error('Conflict'));
    const store = tx.objectStore('ink');
    const request = store.get(key);
    request.onsuccess = () => { result = request.result; run?.(result,store,tx); };
  });
}
// Keep serialization off the pointer callback. Coalesce rapid strokes, but
// never postpone the first pending snapshot for more than one second.
let snapshot, scheduled, firstChange;
function dirty() {
  statusLine('Saving…');
  firstChange ??= performance.now();
  clearTimeout(scheduled);
  scheduled = setTimeout(flush,Math.min(300,1000-(performance.now()-firstChange)));
}
async function flush() {
  if (firstChange !== undefined) {
    clearTimeout(scheduled);
    latest = snapshot();
    firstChange = undefined;
  }
  if (writing || latest === committed || !latest) return;
  writing = true;
  el('retry').hidden = true;
  try {
    while (latest !== committed) {
      const snapshot = latest;
      await transaction('readwrite',(current,store,tx) => {
        if (current !== committed) return tx.abort();
        store.put(snapshot,key);
      });
      committed = snapshot;
    }
    if (firstChange === undefined) { statusLine('Saved'); warning(''); }
  } catch (error) {
    statusLine('Unsaved');
    el('retry').hidden = false;
    warning(error.message === 'Conflict' ? 'Page changed elsewhere. Download your ink before reloading.' :
      'Save failed. Download your ink and retry from Page options.');
  } finally { writing = false; }
}

// Read one legacy or current record at a time. Only compact summaries survive
// the cursor, and the GPUI view receives just the visible rows.
function readLibrary(action) {
  return new Promise((resolve,reject) => {
    const tx = db.transaction('ink','readonly');
    const records = [];
    const cursor = tx.objectStore('ink').openCursor();
    cursor.onsuccess = () => {
      const entry = cursor.result;
      if (!entry) return;
      const summary = typeof entry.value === 'string' && action('summary',entry.value);
      const [title,detail] = summary ? JSON.parse(summary) : ['Unreadable notebook','Open for recovery'];
      const current = entry.key === key;
      const suffix = entry.key === 'first' ? 'Original' : String(entry.key).slice(0,6);
      records.push({key:entry.key,title,detail:detail+' · '+suffix+(current?' · Open':''),current});
      entry.continue();
    };
    tx.onabort = () => reject(tx.error);
    tx.oncomplete = () => resolve(records.sort((a,b)=>a.title.localeCompare(b.title)));
  });
}

function setupLibrary(action,paint,options) {
  const catalog = el('catalog');
  const library = el('library');
  const naming = el('naming');
  const header = el('title');
  const editable = !el('surface').hidden;
  let records = [], start = 0, rename = false;
  function title() {
    header.textContent = editable ? JSON.parse(latest).title || 'My notebook' : 'Recovery';
    document.title = header.textContent+' · Paperly';
  }
  function showRows() {
    if (catalog.hidden) return;
    const query = el('search').value.trim().toLocaleLowerCase();
    const filtered = records.filter(row=>row.title.toLocaleLowerCase().includes(query));
    const count = Math.max(1, Math.floor((catalog.clientHeight-132)/84));
    start = Math.min(start,Math.max(0,filtered.length-1));
    const visible = filtered.slice(start,start+count);
    action('library',JSON.stringify(visible.map(row=>[row.title,row.detail,row.current])));
    paint();
    el('rows').replaceChildren(...visible.map(row=>{
      const button = document.createElement('button');
      button.setAttribute('aria-label',row.title+', '+row.detail);
      button.onclick = () => {
        if (row.current) closeLibrary();
        else location.hash = row.key === 'first' ? '' : row.key;
      };
      return button;
    }));
    el('prev').disabled = start === 0;
    el('next').disabled = start+count >= filtered.length;
    el('range').textContent = filtered.length ? (start+1)+'–'+(start+visible.length)+' of '+filtered.length : '0 notebooks';
    el('prev').onclick = () => { start=Math.max(0,start-count); showRows(); };
    el('next').onclick = () => { start+=count; showRows(); };
  }
  function mode(open) {
    catalog.hidden = el('create').hidden = !open;
    el('status').hidden = el('options').hidden = open;
    el('surface').hidden = el('shelf').hidden = open || !editable;
    library.textContent = open ? '‹ Back' : '‹ Library';
    if (open) header.textContent='Paperly';
    else title();
  }
  function closeLibrary() {
    action('editor','');
    mode(false);
    paint();
  }
  library.disabled = false;
  title();
  library.onclick = async () => {
    if (!catalog.hidden) return closeLibrary();
    if (firstChange !== undefined) await flush();
    if (writing || latest !== committed || firstChange !== undefined) {
      warning('Wait for Saved or retry from Options before switching notebooks.');
      return;
    }
    if (!action('library','[]')) return;
    library.disabled = true;
    mode(true);
    el('create').disabled = true;
    el('search').value = '';
    el('rows').replaceChildren();
    start = 0;
    records = [];
    try {
      records = await readLibrary(action);
      showRows();
      el('create').disabled = false;
    } catch {
      closeLibrary();
      warning('Could not read the library. Your notebooks were left in place.');
    } finally { library.disabled = false; }
  };
  el('search').oninput = () => { start=0; showRows(); };
  new ResizeObserver(showRows).observe(catalog);
  function nameNotebook(edit) {
    rename = edit;
    el('prompt').textContent = edit ? 'Rename notebook' : 'New notebook';
    el('confirm').textContent = edit ? 'Rename' : 'Create';
    el('paper').hidden = edit;
    el('name').value = edit ? header.textContent : '';
    el('nameError').textContent = '';
    naming.showModal();
    el('name').focus();
    el('name').select();
  }
  el('create').onclick = () => nameNotebook(false);
  el('rename').onclick = () => { options.close(); nameNotebook(true); };
  el('cancel').onclick = () => naming.close();
  el('nameForm').onsubmit = async event => {
    event.preventDefault();
    const name = el('name').value.trim();
    const result = action(rename ? 'rename' : el('ruled').checked ? 'new' : 'new-blank',name);
    if (!result) { el('nameError').textContent='Enter a notebook name of up to 80 characters.'; return; }
    if (rename) { flush(); title(); naming.close(); return; }
    const id = JSON.parse(result).id;
    el('confirm').disabled = el('cancel').disabled = true;
    try {
      await transaction('readwrite',(_,store)=>store.add(result,id));
      location.hash=id;
    } catch {
      el('nameError').textContent='Could not save a new notebook. Check available storage.';
    } finally { el('confirm').disabled = el('cancel').disabled = false; }
  };
}

async function mount(pointer, action, draw) {
  snapshot = () => action('snapshot','');
  let frame = 0;
  let requestedPersistence = false;
  function paint() {
    if (!frame) frame = requestAnimationFrame(() => { frame = 0; draw(); });
  }
  function command(name,data='') { action(name,data); paint(); }
  for (const name of tools) {
    const button = document.createElement('button');
    button.id = name;
    button.ariaLabel = name === 'fit' ? 'Fit page' : name;
    button.onclick = () => command(name);
    el('shelf').append(button);
  }
  const dialog = document.querySelector('dialog');
  document.querySelector('body > canvas')?.addEventListener('webglcontextlost', () =>
    warning('Graphics interrupted. Download your ink before reloading.'));
  el('options').onclick = () => dialog.showModal();
  el('rule').onclick = () => { command('rule'); dialog.close(); };
  el('retry').onclick = () => { dialog.close(); flush(); };
  el('finger').onchange = e => command('finger',String(e.target.checked));
  el('backup').onclick = () => {
    if (firstChange !== undefined) flush();
    const a = document.createElement('a');
    a.href = URL.createObjectURL(new Blob([latest],{type:'application/json'}));
    a.download = latest === committed && el('surface').hidden ? 'Paperly-recovery.json' : 'Paperly-ink.json';
    a.click();
    setTimeout(() => URL.revokeObjectURL(a.href),60000);
  };
  el('restore').onclick = () => el('file').click();
  el('file').onchange = async () => {
    const file = el('file').files[0];
    el('file').value = '';
    if (!file) return;
    try {
      if (file.size > 16000000 || firstChange !== undefined || writing || latest !== committed) throw Error();
      const copy = action('copy',new TextDecoder('utf-8',{fatal:true}).decode(await file.arrayBuffer()));
      if (!copy) throw Error();
      const id = JSON.parse(copy).id;
      await transaction('readwrite',(_,store) => store.add(copy,id));
      location.hash = id;
    } catch { dialog.close(); warning('Restore failed. Check the ink file, storage and save status.'); }
  };
  window.addEventListener('hashchange',() => {
    if (firstChange === undefined && !writing && latest === committed) {
      el('surface').hidden = el('shelf').hidden = true;
      location.reload();
    }
    else {
      history.replaceState(null,'',key === 'first' ? '/' : '#' + key);
      warning('Finish saving or download your ink before switching pages.');
    }
  });
  try {
    db = await new Promise((resolve,reject) => {
      const open = indexedDB.open('paperly-web',1);
      open.onupgradeneeded = () => open.result.createObjectStore('ink');
      open.onerror = open.onblocked = reject;
      open.onsuccess = () => resolve(open.result);
    });
    committed = await transaction('readonly');
    if (committed === undefined && key === 'first') {
      latest=action('load','');
      statusLine('Saving…');
      flush();
    } else {
      if (typeof committed !== 'string' || !committed || !action('load',committed)) throw Error();
      latest = committed;
      statusLine('Saved');
    }
  } catch {
    clearTimeout(startup);
    statusLine('Unavailable');
    warning('Could not open local ink. Editing disabled to protect existing data.');
    if (typeof committed === 'string') {
      latest = committed;
      el('options').disabled = false;
      el('options').textContent = 'Download raw copy';
      el('options').onclick = el('backup').onclick;
      setupLibrary(action,paint,dialog);
    }
    return;
  }
  clearTimeout(startup);
  if (el('retry').hidden) warning('');
  paint();
  el('options').disabled = false;
  const surface = el('surface');
  surface.hidden = el('shelf').hidden = false;
  setupLibrary(action,paint,dialog);
  for (const type of ['pointerdown','pointermove','pointerup','pointercancel','lostpointercapture']) {
    surface.addEventListener(type,e => {
      if (type === 'pointerdown') {
        try { surface.setPointerCapture(e.pointerId); } catch {}
        if (!requestedPersistence) {
          requestedPersistence = true;
          navigator.storage?.persist?.().catch(()=>{});
        }
      }
      const rect = surface.getBoundingClientRect();
      const samples = type === 'pointermove' && e.getCoalescedEvents?.();
      for (const p of samples?.length ? samples : [e]) {
        if (pointer(p,rect.left,rect.top)) paint();
      }
    });
  }
  window.addEventListener('pagehide',flush);
  document.addEventListener('visibilitychange',() => { if (document.hidden) flush(); });
  window.addEventListener('keydown',e => {
    if (el('catalog').hidden && !el('naming').open && !dialog.open && (e.metaKey || e.ctrlKey) && e.key.toLowerCase()==='z') {
      e.preventDefault();
      command(e.shiftKey?'redo':'undo');
    }
  });
}
