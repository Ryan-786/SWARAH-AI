(async ()=>{
  try {
    const res = await fetch('http://127.0.0.1:8787/api/ai-call', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Origin': 'http://localhost:52130'
      },
      body: JSON.stringify({contacts:[{name:'Test',phone:'+123'}], script:'hello'})
    });
    console.log('status', res.status);
    console.log(await res.text());
  } catch (e) {
    console.error('ERROR', e && e.message ? e.message : e);
  }
})();
