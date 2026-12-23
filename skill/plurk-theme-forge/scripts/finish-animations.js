(async () => {
  const anims = document.getAnimations({subtree: true});
  let n = 0;
  for (const a of anims) { try { a.finish(); n++; } catch (e) {} }
  await new Promise(r => setTimeout(r, 250));
  return { finished: n, remaining: document.getAnimations({subtree: true}).filter(a => a.playState === 'running').length, cardOpacity: getComputedStyle(document.querySelector('.block_cnt .plurk_cnt')).opacity, labelOpacity: getComputedStyle(document.querySelector('.bottom_start.day_start')).opacity };
})()
