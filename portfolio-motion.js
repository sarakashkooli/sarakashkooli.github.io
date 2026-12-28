'use strict';
document.addEventListener('DOMContentLoaded',()=>{
  const body=document.body, control=document.getElementById('motion-controls'), toggle=document.getElementById('motion-toggle');
  const media=window.matchMedia('(prefers-reduced-motion: reduce)');
  const setMotion=on=>{body.classList.toggle('motion-on',on&&!media.matches);if(toggle){toggle.setAttribute('aria-pressed',String(on&&!media.matches));toggle.textContent=on&&!media.matches?'Pause research animations':'Play research animations';}};
  if(control&&toggle){control.hidden=media.matches;toggle.addEventListener('click',()=>setMotion(!body.classList.contains('motion-on')));media.addEventListener('change',()=>{setMotion(false);control.hidden=media.matches;});}
  const photo=new Image();photo.onload=()=>body.classList.add('photo-visuals');photo.src='research-visuals.webp';
  const cv=document.getElementById('original-cv-link');if(cv){fetch('Kashkooli_Sara_CV.pdf',{method:'HEAD',cache:'no-store'}).then(response=>{if(response.ok&&response.headers.get('content-type')?.includes('pdf')){cv.href='Kashkooli_Sara_CV.pdf';cv.textContent='Download original academic CV ↓';cv.setAttribute('download','');}}).catch(()=>{});}
});
