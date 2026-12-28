'use strict';
document.addEventListener('DOMContentLoaded',()=>{
  const toggle=document.getElementById('toggle');
  const menu=document.getElementById('menu');
  if(toggle&&menu){
    const close=()=>{menu.classList.remove('open');toggle.setAttribute('aria-expanded','false');};
    toggle.addEventListener('click',()=>{const open=menu.classList.toggle('open');toggle.setAttribute('aria-expanded',String(open));});
    menu.querySelectorAll('a').forEach(a=>a.addEventListener('click',close));
    document.addEventListener('keydown',e=>{if(e.key==='Escape'&&menu.classList.contains('open')){close();toggle.focus();}});
    window.matchMedia('(min-width:981px)').addEventListener('change',close);
  }
  const filters=Array.from(document.querySelectorAll('.filter[data-filter]'));
  const pubs=Array.from(document.querySelectorAll('.pub[data-topic]'));
  const count=document.getElementById('pub-count');
  const search=document.getElementById('pub-search');
  const clear=document.getElementById('pub-clear');
  const empty=document.getElementById('pub-empty');
  const searchBox=document.getElementById('pub-search-box');
  let topic='all';
  const refresh=()=>{
    const words=(search?.value||'').trim().toLowerCase().split(/\s+/).filter(Boolean);
    let visible=0;
    for(const pub of pubs){const matchTopic=topic==='all'||pub.dataset.topic.split(' ').includes(topic);const content=(pub.textContent+' '+pub.querySelector('a.arrow')?.href).toLowerCase();const show=matchTopic&&words.every(word=>content.includes(word));pub.hidden=!show;if(show)visible++;}
    if(count)count.textContent=visible+' of '+pubs.length+' articles';
    if(empty)empty.hidden=visible!==0;
  };
  if(searchBox)searchBox.hidden=false;
  filters.forEach(button=>button.addEventListener('click',()=>{topic=button.dataset.filter;filters.forEach(b=>b.setAttribute('aria-pressed',String(b===button)));refresh();}));
  search?.addEventListener('input',refresh);
  clear?.addEventListener('click',()=>{if(search){search.value='';search.focus();}topic='all';filters.forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.filter==='all')));refresh();});
  refresh();
});