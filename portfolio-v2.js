'use strict';
document.addEventListener('DOMContentLoaded',()=>{
  const toggle=document.getElementById('toggle');
  const menu=document.getElementById('menu');
  if(toggle&&menu){
    const close=()=>{menu.classList.remove('open');toggle.setAttribute('aria-expanded','false');};
    toggle.addEventListener('click',()=>{const open=menu.classList.toggle('open');toggle.setAttribute('aria-expanded',String(open));});
    menu.querySelectorAll('a').forEach(a=>a.addEventListener('click',close));
    document.addEventListener('keydown',e=>{if(e.key==='Escape'){close();toggle.focus();}});
    window.matchMedia('(min-width:701px)').addEventListener('change',close);
  }
  const filters=Array.from(document.querySelectorAll('.filter[data-filter]'));
  const pubs=Array.from(document.querySelectorAll('.pub[data-topic]'));
  const count=document.getElementById('pub-count');
  filters.forEach(button=>button.addEventListener('click',()=>{
    const topic=button.dataset.filter;let visible=0;
    filters.forEach(b=>b.setAttribute('aria-pressed',String(b===button)));
    pubs.forEach(p=>{const show=topic==='all'||p.dataset.topic.split(' ').includes(topic);p.hidden=!show;if(show)visible++;});
    if(count)count.textContent=visible+' of '+pubs.length+' articles';
  }));
  const printBtn=document.getElementById('print-cv');
  if(printBtn)printBtn.addEventListener('click',()=>window.print());
});