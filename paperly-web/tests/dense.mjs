import { chromium } from 'playwright';
const browser = await chromium.launch({timeout:180000});
try {
 const page = await browser.newPage({viewport:{width:820,height:1180}});
 page.setDefaultTimeout(120000);
 page.on('pageerror',e=>console.error(e.message));
 await page.goto('http://127.0.0.1:8098/');
 await page.waitForSelector('#surface:visible');
 await page.waitForFunction(()=>document.querySelector('#status').textContent==='Saved');
 for (const count of [0,1000]){
  await page.evaluate(async count=>{
    const request=indexedDB.open('paperly-web');
    await new Promise((resolve,reject)=>{
      request.onsuccess=()=>{
        const tx=request.result.transaction('ink','readwrite');
        tx.oncomplete=resolve;tx.onabort=reject;
        const store=tx.objectStore('ink');
        const get=store.get('first');
        get.onsuccess=()=>{
          const data=JSON.parse(get.result);
          data.strokes=Array.from({length:count},(_,i)=>({
            id:crypto.randomUUID(),color:0x202721,width:1.5,
            samples:Array.from({length:25},(_,j)=>({x:25+i%40*13+j/2,y:55+Math.floor(i/40)*28+Math.sin(j/4)*6,t:j,pressure:null}))
          }));
          store.put(JSON.stringify(data),'first');
        };
      };
    });
  },count);
  await page.reload();
  await page.waitForSelector('#surface:visible');
  await page.waitForTimeout(1500);
  const stats=await page.evaluate(async()=>{
    const surface=document.querySelector('#surface');
    const frame=()=>new Promise(resolve=>requestAnimationFrame(resolve));
    const event=(type,i)=>surface.dispatchEvent(new PointerEvent(type,{pointerType:'pen',pointerId:101,clientX:136+i*6,clientY:235+i,button:0}));
    event('pointerdown',0);
    let prev=await frame();
    const times=[];
    for(let i=1;i<=42;i++){
      event('pointermove',i);
      const now=await frame();
      if(i>2) times.push(now-prev);
      prev=now;
    }
    const t=performance.now();
    event('pointerup',43);
    const sync=performance.now()-t;
    while(document.querySelector('#status').textContent!=='Saved')await frame();
    times.sort((a,b)=>a-b);
    return {median:times[20],p95:times[37],penUp:sync,saved:performance.now()-t};
  });
  console.log(count,stats);
  if(count) await page.screenshot({path:'artifacts/dense-'+process.argv[2]+'.png'});
 }
} finally {await browser.close()}
