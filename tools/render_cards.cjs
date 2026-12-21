// Rebuild printed faces on Windows from the approved, text-free portraits.
// npm install --prefix .local --no-audit --no-fund @napi-rs/canvas@1.2.1
// node tools/render_cards.cjs
const {createCanvas, loadImage, Path2D, GlobalFonts} = require('../.local/node_modules/@napi-rs/canvas')
const {mkdirSync, readFileSync, writeFileSync} = require('node:fs')
const path = require('node:path')
const root = path.resolve(__dirname, '..')
const out = path.join(root, 'assets', 'abilities')
const fonts = path.join(process.env.WINDIR || 'C:/Windows', 'Fonts')
for (const [file, family] of [['ARIALNB.TTF','CardBody'], ['GARA.TTF','CardTitle']]) {
  if (!GlobalFonts.registerFromPath(path.join(fonts, file), family)) throw new Error('Missing ' + file)
}

// Line breaks belong to the printed layout. Text and colors come from the game.
const settings = {
  wager: [34, [
    '[You cannot be in this government.]',
    'Publicly bet that this government',
    'will enact a Liberal or Fascist policy.',
    'If right, draw two random abilities',
    'and keep them. You may play',
    'one of those as a free ability.',
    'If you’re wrong, gain the Unpopular',
    'effect at the start of the next round.',
    'If no policy is enacted, take this',
    'ability back as a free ability.'
  ]],
  scavenger: [37, [
    '[Right after another player dies,]',
    'look at their unused abilities',
    'and take one as a free ability.'
  ]],
  benefactor: [37, [
    '[Right after another player reveals',
    'an ability,] Equip a random',
    'enchantment to their ability.'
  ]],
  oracle: [37, [
    '[When there are four or more',
    'policies in the policy deck,]',
    'look at the first and fourth policy',
    'tiles of the policy deck.',
    'You may swap them.'
  ]],
  pactmaker: [37, [
    'You and target player,',
    'place a random artifact on each other.'
  ]],
  runoff: [37, [
    '[Right after a failed election,]',
    'Target a different eligible Chancellor',
    'and have the table vote again.'
  ]],
  blackmailer: [37, [
    'Target another player.',
    'They gain the Blackmailed effect.'
  ]],
  'blackmailer-one-vote': [33, [
    '[Reveal this ability before voting.]',
    'Target another player who can vote.',
    'Privately name upvote or downvote.',
    'If they voted against your demand,',
    'they must give you an unused ability',
    'of their choice as a free ability.'
  ]],
  blackmailed: [29, [
    'Each round the Blackmailer',
    'privately demands an',
    'upvote or a downvote.',
    'If you vote against their demand,',
    'you must give them an ability card',
    'from your hand if possible.',
    'You remain Blackmailed.',
    'After three rounds have ended,',
    'remove this effect.'
  ]],
  conspirator: [33, [
    'Target another player. You both',
    'place a vote card face down, then',
    'reveal at the same time.',
    'Both Yes — Each draws two random',
    'abilities from the ability deck and',
    'keeps one as a free ability.',
    'One No — The No player steals an ability',
    'from the Yes player as a free ability',
    'or draws three cards from the ability deck',
    'and keeps one as a free ability.',
    'Both No — Neither gets anything.'
  ]],
  smuggler: [34, [
    '[As the president, after drawing three',
    'policy tiles,] Place the policy tile you',
    'would discard face down on Smuggler',
    'instead of the discard pile.',
    '[Before voting], you may place it',
    'face down on top of the policy deck.',
    '(If you die or the policy deck reshuffles',
    'first, shuffle it back into the deck.)'
  ]]
}

// An unpublished ability can use the same frame without adding it to the
// catalog, editing the released layouts or supplying a public URL.
async function draftAbility(id) {
  if (!/^[a-z][a-z0-9_-]{0,47}$/.test(id || '')) throw new Error('Expected --draft <card-id>')
  const input = path.join(root, 'inbox', id)
  const {name, symbols=[], lines, fontSize=34} = JSON.parse(readFileSync(input+'.json', 'utf8'))
  if (typeof name!=='string' || !name.trim() || name!==name.trim() || name.length>26 || /[<>\[\]&\x00-\x1f]/.test(name))
    throw new Error('Use a plain card name of up to 26 characters')
  if (!Array.isArray(lines) || !lines.length || !lines.every(line=>typeof line==='string' && line.trim()))
    throw new Error('Supply one nonempty string per printed line')
  if (!Number.isInteger(fontSize) || fontSize<29 || fontSize>42) throw new Error('Use a body size from 29 to 42')
  if (!Array.isArray(symbols) || new Set(symbols).size!==symbols.length) throw new Error('Check the interaction symbols')
  const description = lines.map(line=>line.trim()).join(' ')
  const plain = lines.map(line=>line.replace(/\[(?:[0-9a-fA-F]{6}|-)\]/g,'').trim().replace(/\s+/g,' '))
  if (plain.some(line=>!line)) throw new Error('Each line needs printable text')
  const folder = path.join(root,'build','drafts')
  mkdirSync(folder,{recursive:true})
  const spec = {name,description,symbols}
  await render(id, {spec, input:input+'.png', output:path.join(folder,id+'.png'), layout:[fontSize,plain]})
  writeFileSync(path.join(folder,id+'.json'),JSON.stringify(spec,null,2)+'\n')
}

async function render(id, draft) {
  const folder = ({'blackmailer-one-vote':'sets/versions', blackmailed:'sets/effects'})[id] || 'additions'
  const card = draft ? draft.spec : JSON.parse(readFileSync(path.join(root, folder, id + '.json'), 'utf8'))
  const effect = card.kind==='Effect'
  const portrait = id === 'blackmailer-one-vote' ? 'blackmailer' : id
  const artFile = effect ? 'blackmailed-lace.png' : path.join('anime', portrait + '.png')
  const art = await loadImage(draft ? draft.input : path.join(out, 'art', artFile))
  if (!effect && (art.width !== 640 || art.height !== 960)) throw new Error('Expected 640 × 960 portrait for ' + id)
  const canvas = createCanvas(750, 1050), ctx = canvas.getContext('2d')
  ctx.fillStyle = '#030304'
  ctx.fillRect(0,0,750,1050)
  ctx.lineCap = ctx.lineJoin = 'round'
  function pathDraw(d, fill, stroke, w=2) {
    const p = new Path2D(d)
    if (fill) {ctx.fillStyle=fill; ctx.fill(p)}
    if (stroke) {ctx.strokeStyle=stroke; ctx.lineWidth=w; ctx.stroke(p)}
  }
  function gradient(x,y,x2,y2,stops) {
    const g = ctx.createLinearGradient(x,y,x2,y2)
    for (const [p,col] of stops) g.addColorStop(p,col)
    return g
  }
  function mirror(fn) {
    fn()
    ctx.save();ctx.translate(750,0);ctx.scale(-1,1);fn();ctx.restore()
  }
  function star(x,y,r,fill) {
    ctx.save();ctx.translate(x,y);ctx.scale(r,r)
    pathDraw('M0 -1 L.24 -.29 L.96 -.29 L.38 .14 L.58 .83 L0 .42 L-.58 .83 L-.38 .14 L-.96 -.29 L-.24 -.29 Z',fill)
    ctx.restore()
  }
  const gold = gradient(0,34,0,1010,[[0,'#fff9db'],[.16,'#dbb577'],[.35,'#fff7ce'],[.62,'#e6b86c'],[.8,'#fff7d2'],[1,'#f2d197']])
  const frame = 'M104 56 H646 Q640 107 694 109 L694 822 Q686 864 579 881 Q375 930 171 881 Q64 864 56 822 L56 109 Q110 107 104 56 Z'
  ctx.save()
  ctx.clip(new Path2D(frame))
  if (effect) {
    ctx.drawImage(art,55,-3,640,640)
  } else ctx.drawImage(art,55,54,640,960)
  const [fontSize, lines] = draft ? draft.layout : settings[id]
  const sections=draft ? [] : ({conspirator:[3,6,10], smuggler:[4,6], 'blackmailer-one-vote':[3], blackmailed:[3,7], wager:[3,6,8]})[id] || []
  const bottom=effect ? 923 : 829, lineHeight=fontSize*(sections.length ? 1.11 : 1.17)
  const top=bottom-lineHeight*lines.length-9*sections.length
  if (draft && top<300) throw new Error('Too many lines. Shorten the rules to leave room for the illustration.')
  ctx.fillStyle=gradient(0,top-58,0,915,[[0,'#05041000'],[.24,'#07041762'],[.88,'#060414a6'],[1,'#000000b0']])
  if (!effect) ctx.fillRect(50,top-58,650,Math.max(420,980-top))
  ctx.restore()
  pathDraw(frame,null,'#ac824c',2.2)

  // Fine gold scrollwork, four stars, and a folded parchment name ribbon.
  ctx.save()
  if (effect) {
    ctx.beginPath();ctx.rect(0,0,750,499);ctx.clip()
  }
  mirror(()=>{
    pathDraw('M374 49 L99 49 M49 99 L49 835 M49 854 V931 C69 882 123 897 146 884 M49 915 Q81 873 135 878 M30 790 C25 866 125 872 183 885 M49 937 C96 897 147 937 92 1005 M98 999 H375 M115 997 C146 989 162 973 165 947 M186 1011 C192 974 298 946 321 938 M221 918 C136 963 303 993 375 998',null,gold,3.6)
    pathDraw('M29 89 C60 113 112 82 83 48 Q77 40 67 39 M26 130 C83 158 129 102 99 71 M61 135 V785 M116 57 H375 M30 974 C51 920 140 965 87 1009 M108 965 C83 914 32 958 30 978',null,gold,2.4)
    pathDraw('M47 132 C21 129 30 113 24 114 Q25 130 47 132 M111 867 Q78 863 58 847 Q84 865 111 867 M345 984 Q333 977 352 958 Q344 973 357 987 Q344 988 337 982 Z',gold)
    star(59,68,15,gold);star(59,992,15,gold)
  })
  ctx.restore()
  // Core effect cards put a parchment name above a dark, inset rules panel.
  if (effect) {
    const velvet = gradient(0,533,0,999,[[0,'#1c0d27'],[.35,'#4a2260'],[.75,'#31163e'],[1,'#160b24']])
    pathDraw('M49 495 Q375 600 701 495 L701 921 Q658 921 647 998 H103 Q92 921 49 921 Z',velvet,gold,3)
    ctx.save()
    ctx.fillStyle='#c393d5'
    for(let i=0;i<185;i++){
      const x=55+(i*97%637),y=540+((i*i*313+91*i)%432)
      if(y>900 && (x<112 || x>638)) continue
      ctx.globalAlpha=.14+(i%13)*.041
      ctx.beginPath();ctx.arc(x,y,(i%7)*.33+.5,0,Math.PI*2);ctx.fill()
    }
    ctx.restore()
    pathDraw('M84 625 Q84 584 128 584 H622 Q666 584 666 625 V922 Q666 963 622 963 H128 Q84 963 84 922 Z','#060407',gold,3)
    mirror(()=>{
      pathDraw('M29 961 C60 937 112 968 83 1002 Q77 1010 67 1011 M26 920 C83 892 129 948 99 979 M62 567 V908 M46 575 Q52 522 160 520 M49 600 Q77 541 165 541',null,gold,2.6)
      star(59,992,15,gold)
    })
  }
  ctx.save()
  if (effect) ctx.translate(0,-377)
  mirror(()=>{
    pathDraw('M159 887 L108 905 L133 923 L109 955 L175 942 L188 912 Z',gradient(115,906,170,923,[[0,'#f9f1d2'],[.6,'#d6bf99'],[1,'#72553b']]),'#100e11',4)
    pathDraw('M156 910 Q197 922 178 944 Q140 937 156 910 Z','#85603d','#110b0a',2)
  })
  const banner='M149 854 Q375 912 601 854 Q587 900 601 921 Q375 977 149 921 Q163 900 149 854 Z'
  pathDraw(banner,gradient(150,0,600,0,[[0,'#bca279'],[.055,'#f7edcf'],[.27,'#fff9e8'],[.55,'#f7f0dd'],[.89,'#fff8e4'],[1,'#baa481']]),'#141112',4)
  pathDraw('M158 862 Q375 918 592 862 M157 915 Q375 969 593 915',null,'#ab885c',1.4)
  // Letter positions follow the ribbon's curve.
  ctx.fillStyle='#0c080a';ctx.font='bold 54px CardTitle'
  let cursor=-ctx.measureText(card.name).width/2
  if (draft && -2*cursor>432) throw new Error('Shorten the name to fit the ribbon')
  for (const c of card.name) {
    const width=ctx.measureText(c).width, x=cursor+width/2
    ctx.save(); ctx.translate(375+x,932-x*x*.00054);ctx.rotate(-.00108*x)
    ctx.fillText(c,-width/2,0);ctx.restore()
    cursor+=width
  }
  ctx.restore()
  if (!effect) {
    ctx.save();ctx.shadowColor='#ffe198';ctx.shadowBlur=10
    star(375,972,17,'#fff6d9');ctx.restore()
  }

  // Interaction badges in the same position as the core ability deck.
  ;(card.symbols || []).forEach((symbol,i)=>{
    ctx.save();ctx.translate(655,172+55*i)
    const color=({lock:'#48e682',puppet:'#ffcc50',mask:'#ff464b',book:'#ce8bff'})[symbol]
    ctx.fillStyle='#100e12dd';ctx.strokeStyle=color;ctx.lineWidth=3.1
    ctx.beginPath();ctx.arc(0,0,24.5,0,Math.PI*2);ctx.fill();ctx.stroke()
    if(symbol==='lock'){
      pathDraw('M-8 -2 V-9 C-8 -19 8 -19 8 -9 V-2',null,color,4)
      pathDraw('M-12 -4 H12 V14 H-12 Z',color)
      pathDraw('M0 3 V8',null,'#132c23',4)
    } else if(symbol==='puppet'){
      pathDraw('M-13 -15 L13 -10 M-13 -10 L13 -15 M-12 -11 V1 M12 -11 V1 M-11 0 L0 4 L11 0 M0 4 V10 M-7 16 L0 9 L7 16',null,color,3.2)
      ctx.beginPath();ctx.arc(0,-3,4,0,2*Math.PI);ctx.fillStyle=color;ctx.fill()
    } else if(symbol==='book'){
      pathDraw('M-16 -11 Q-8 -14 0 -9 Q8 -14 16 -11 V11 Q8 8 0 14 Q-8 8 -16 11 Z',color)
      pathDraw('M0 -8 V12 M-12 -5 L-5 -3 M-12 1 L-5 3 M12 -5 L5 -3 M12 1 L5 3',null,'#2f1a43',2)
    } else if(symbol==='mask'){
      pathDraw('M-18 -11 Q-7 -6 0 -7 Q7 -6 18 -11 Q17 13 0 15 Q-17 13 -18 -11 Z',color)
      pathDraw('M-13 -4 Q-5 -5 -3 2 Q-11 3 -13 -4 M13 -4 Q5 -5 3 2 Q11 3 13 -4 M-6 6 Q0 9 6 6 Q0 14 -6 6','#210911')
    } else throw new Error('Unknown interaction mark')
    ctx.restore()
  })

  const palette={FF4040:'#ff6350',DAA520:'#ffce45','3BC05E':'#69ed88',FFFFFF:'#ffffff',
    '0080F8':'#55acff','40E0D0':'#6de6dc'}
  if (effect) palette.FFFFFF='#fff1d8'
  let color='FFFFFF'
  const words=[]
  for (const run of card.description.split(/(\[(?:[0-9A-Fa-f]{6}|-)\])/)) {
    if(/^\[(?:[0-9A-Fa-f]{6}|-)\]$/.test(run)) color=run.slice(1,-1)
    else if (run.trim()) for(const text of run.trim().split(/\s+/)) words.push({text,color:palette[color]})
  }
  if (draft && words.some(w=>!w.color)) throw new Error('Use the album palette and put [-] at the end')
  if(words.map(w=>w.text).join(' ')!==lines.join(' ')) throw new Error(id+' print and hover text differ')
  ctx.font=fontSize+'px CardBody'
  ctx.lineWidth=7.4;ctx.strokeStyle='#080407'
  const measure = s=>ctx.measureText(s).width
  lines.forEach((line,i)=>{
    const spans=words.splice(0,line.split(' ').length)
    const width=spans.reduce((n,v)=>n+measure(v.text),0)+(spans.length-1)*measure(' ')
    if(width>(effect ? 550 : 615)) throw new Error(id+' line too long: '+width+' '+line)
    ctx.save();ctx.translate(375-width/2,top+lineHeight*(i+1)+9*sections.filter(j=>j<=i).length)
    for(const mode of ['stroke','fill']){
      let x=0
      for(const v of spans){
        if(mode==='stroke')ctx.strokeText(v.text,x,0)
        else {ctx.fillStyle=v.color;ctx.fillText(v.text,x,0)}
        x+=measure(v.text)+measure(' ')
      }
    }
    ctx.restore()
  })
  writeFileSync(draft ? draft.output : path.join(out,card.face_file),canvas.toBuffer('image/png'))
  console.log('Printed '+id+' at 750 x 1050')
}
const selected=process.argv.slice(2)
;(async()=>{
  if (selected[0]==='--draft') {
    if (selected.length!==2) throw new Error('Expected --draft <card-id>')
    return draftAbility(selected[1])
  }
  for(const name of selected.length ? selected : Object.keys(settings)){
    if (!Object.hasOwn(settings,name)) throw new Error('Unknown ability '+name)
    await render(name)
  }
})()
