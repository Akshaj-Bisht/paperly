import { chromium, webkit } from 'playwright';
import assert from 'node:assert/strict';
import { mkdir, readFile } from 'node:fs/promises';

const url = 'http://127.0.0.1:8097/';
await mkdir('artifacts',{recursive:true});
for (const engine of [chromium,webkit]) {
  if (process.argv[2] && process.argv[2] !== engine.name()) continue;
  let browser;
  try {
    browser = await engine.launch({timeout:180000});
    console.log(engine.name(),browser.version());
    const context = await browser.newContext({viewport:{width:820,height:1180}});
    const page = await context.newPage();
    const errors = [];
    page.setDefaultTimeout(90000);
    page.on('pageerror',e=>{errors.push(e.message);console.error(e.message)});
    page.on('console',msg=>{if (/backend|webgl|webgpu|error|panic/i.test(msg.text())) console.log(msg.text().slice(0,400))});
    const ready = async () => {
      await page.waitForSelector('#surface:visible');
      await page.waitForFunction(()=>document.querySelector('body > canvas')?.width>100);
      await page.waitForTimeout(800);
    };
    const saved = async () => page.waitForFunction(()=>document.querySelector('#status').textContent==='Saved');
    const shot = async label => {
      await page.waitForTimeout(600);
      await page.screenshot({path:'artifacts/'+engine.name()+'-'+label+'.png'});
    };
    await page.goto(url);
    await ready();
    console.log(await page.locator('body > canvas').evaluate(c=>[c.width,c.height]));
    await shot('empty');
    const stroke = async points => {
      await page.mouse.move(...points[0]);
      await page.mouse.down();
      for (const p of points.slice(1)) await page.mouse.move(...p,{steps:5});
      await page.mouse.up();
      await saved();
    };
    await stroke([[170,340],[200,255],[226,310],[257,248],[280,340]]);
    await stroke([[300,310],[380,310]]);
    await stroke([[340,270],[340,350]]);
    await page.click('#color');
    await page.click('#width');
    await stroke([[404,340],[440,248],[487,340],[404,340]]);
    await stroke([[172,374],[266,370],[391,379],[494,372]]);
    await page.click('#erase');
    await stroke([[220,372]]);
    await page.click('#undo');
    await page.click('#redo');
    await page.click('#undo');
    await saved();
    await page.reload();
    await ready();
    await saved();
    await shot('portrait');
    await page.click('#options');
    const [file] = await Promise.all([page.waitForEvent('download'),page.click('#backup')]);
    const data = JSON.parse(await readFile(await file.path(),'utf8'));
    assert.equal(data.strokes.length,5);
    assert.equal(data.revision,9);
    assert.notEqual(data.strokes[0].color,data.strokes[4].color);
    await page.getByText('Done').click();
    for (const [width,height,label] of [[1180,820,'landscape'],[360,740,'narrow']]) {
      await page.setViewportSize({width,height});
      await shot(label);
    }
    const event = (type,pointerType,pointerId) => page.dispatchEvent('#surface',type,
      {pointerType,pointerId,clientX:170,clientY:330,button:0,pressure:0.6});
    await event('pointerdown','touch',2);
    await event('pointerup','touch',2);
    await event('pointerdown','pen',3);
    await event('pointercancel','pen',3);
    assert(await page.isDisabled('#undo'));
    await page.click('#options');
    await page.setInputFiles('#file',{name:'ink.json',mimeType:'application/json',buffer:Buffer.from(JSON.stringify(data))});
    await page.waitForURL(/#.+/);
    await page.waitForFunction(()=>document.querySelector('#status').textContent==='Saved');
    await ready();
    await page.click('#options');
    const [copy] = await Promise.all([page.waitForEvent('download'),page.click('#backup')]);
    const restored = JSON.parse(await readFile(await copy.path(),'utf8'));
    assert.notEqual(restored.id,data.id);
    assert.deepEqual(restored.strokes[1].samples,data.strokes[1].samples);
    await page.getByText('Done').click();
    if (process.env.OFFLINE) {
      await page.waitForFunction(()=>document.querySelector('#offline').textContent.includes('cached'));
      await page.evaluate(()=>navigator.serviceWorker.ready.then(()=>true));
      await context.setOffline(true);
      await page.reload();
      await ready();
      await stroke([[152,360],[217,390]]);
      await page.reload();
      await ready();
      await saved();
      await shot('offline');
    }
    // Exercise the library with two independent copies and a new blank page.
    await page.click('#options');
    await page.click('#rename');
    await page.fill('#name','Geometry');
    await page.click('#confirm');
    await saved();
    const geometry = page.url();
    await page.click('#library');
    await page.waitForSelector('#rows button');
    assert.equal(await page.locator('#rows button').count(),2);
    await page.click('#create');
    await page.fill('#name','Lecture notes');
    await page.uncheck('#ruled');
    await page.click('#confirm');
    await page.waitForURL(location=>location.href!==geometry);
    await page.waitForSelector('#title:text-is("Lecture notes")');
    await ready();
    await stroke([[155,410],[193,450]]);
    await page.click('#library');
    await page.waitForSelector('#rows button:nth-child(3)');
    await shot('library-narrow');
    await page.setViewportSize({width:820,height:1180});
    await shot('library');
    await page.fill('#search','GEO');
    assert.equal(await page.locator('#rows button').count(),1);
    await page.getByRole('button',{name:/Geometry, Ruled/}).click();
    await page.waitForURL(geometry);
    await page.waitForSelector('#title:text-is("Geometry")');
    await ready();
    await page.click('#options');
    const [reopened] = await Promise.all([page.waitForEvent('download'),page.click('#backup')]);
    const existing = JSON.parse(await readFile(await reopened.path(),'utf8'));
    assert.equal(existing.id,restored.id);
    assert.deepEqual(existing.strokes[0],restored.strokes[0]);
    assert.equal(existing.strokes.length,process.env.OFFLINE ? 6 : 5);
    await page.getByText('Done').click();
    // A single pen tap must survive a resting touch and remain editable.
    await event('pointerdown','pen',4);
    await event('pointerdown','touch',5);
    await event('pointerup','touch',5);
    await event('pointerup','pen',4);
    await saved();
    assert(await page.isEnabled('#undo'));
    await page.click('#options');
    const [dotted] = await Promise.all([page.waitForEvent('download'),page.click('#backup')]);
    const last = JSON.parse(await readFile(await dotted.path(),'utf8')).strokes.at(-1);
    assert.equal(last.samples.length,1);
    assert(Math.abs(last.samples[0].pressure-0.6)<0.001);
    await page.getByText('Done').click();
    // Simulate a changed, unreadable record in this isolated test context.
    await page.evaluate(async () => {
      const open = indexedDB.open('paperly-web');
      await new Promise((resolve,reject)=>{
        open.onsuccess = () => {
          const tx = open.result.transaction('ink','readwrite');
          tx.objectStore('ink').put('unreadable',location.hash.slice(1));
          tx.oncomplete = resolve;
          tx.onabort = reject;
        };
      });
    });
    await page.click('#undo');
    await page.waitForFunction(()=>document.querySelector('#status').textContent==='Unsaved');
    await page.reload();
    await page.waitForFunction(()=>document.querySelector('#status').textContent==='Unavailable');
    assert(await page.isHidden('#surface'));
    const [raw] = await Promise.all([page.waitForEvent('download'),page.click('#options')]);
    assert.equal(await readFile(await raw.path(),'utf8'),'unreadable');
    assert.deepEqual(errors,[]);
    console.log('PASS',engine.name());
  } catch (e) {
    console.error(e);
    process.exitCode=1;
  } finally { await browser?.close(); }
}
