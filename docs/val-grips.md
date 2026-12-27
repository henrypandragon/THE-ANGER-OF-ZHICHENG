# 瓦伦希娜的握姿图集

四张正式底图用内置 imagegen 生成透明图层，最后由 Godot 绘制[双刃、刻纹、握柄与手套](../game/characters/val_weapons.gd)。可直接查看[含武器的动作](../preview/motion-03/brass/)。所有新增的握姿参考均取自用户上传的立绘及无 UI 录像。下面按生成次序列出实际提示词，前两张是供后续图层使用的中间稿。

## 中间稿 · [val_sprint_a.png](../.tools/motion-drafts/val_sprint_a.png)

输入为原跑步图集与弓步突刺底图。

```text
Use case: character-sprite edit for a side-scrolling 2D fighting game. Create ONE transparent wide 16:9 sprite sheet, four separate complete sprites in a perfect 2x2 grid with invisible cell edges. First supplied sheet is the edit target: keep this exact adult woman, hat, green eye, cigar in mouth, ash-blonde streaming hair, burgundy long fitted gold-button uniform coat with cream lining, dark leather gloves, burgundy trousers, flat dark boots with ivory soles, proportions and face. Second supplied sheet is reference ONLY for the two unsheathed gold blades and coat details. 
REDRAW THE RUN. Absolute pose requirement in ALL four frames: pure left-facing side profile, head far in front at LEFT, eyes looking LEFT, low accelerating ninja sprint, torso nearly horizontal pitched hard forward (spine just 15-20 degrees above horizontal), BOTH ARMS EXTENDED FAR BACK TO THE RIGHT BEHIND HER, BOTH BLACK GLOVED HANDS BEHIND THE HIPS, each hand gripping a different unsheathed weapon pointing RIGHT, far behind her. One swept-back hand slightly higher carries the gold upward-curving saber, other swept-back hand lower carries the straight slender gold rapier with basket guard. Both long blades clearly separated by negative space, tips trail to the RIGHT beyond coat tails. Her face and chest completely clear: absolutely no arms, hands or weapons in front, no pumping arms, no hand near face. Two hands two swords total. Hair and coat flowing backward RIGHT. No extra hilts. 
Four distinct animation key poses at the same scale, head and waist at similar heights. Top-left: forward near leg reaches out to left, heel touches ground, far rear foot lifted behind. Top-right: near knee bent supporting weight as near foot comes under head, back leg bent behind. Bottom-left: near leg planted vertically under hip, far knee pulling through ahead toward left. Bottom-right: near foot pushes off at far right, near leg stretched straight behind, far knee lifted toward left. Rear arms and blades remain extended backward in every pose. Feet stagger visibly. Keep one boot on the floor per frame. 
Crisp pen outlines and rich flat anime cel colors exactly like reference. All frames face LEFT. Preserve full body from curled hat tip to both boot soles and entire long blade tips. Fill each quadrant with one sprite with 5% blank margin on every side, transparent clear gutters, absolutely no clipping. True transparent PNG. No background, shadows, ground, text, speed effects, motion blur, borders or labels.
```

## 中间稿 · [val_sprint_b.png](../.tools/motion-drafts/val_sprint_b.png)

输入为前一张中间稿。

```text
Edit this running sheet into the SECOND HALF of the same run cycle: opposite LEG leads. Preserve all FOUR of the adult woman's heads and hat positions and her low forward tilt and both arms extended backward holding the two separate long gold blades pointing to the RIGHT exactly as seen. REDRAW LOWER BODY. Left-facing side view, four NEW cels of an actual reciprocal sprint, now the leg furthest from the viewer (darker burgundy, partly behind coat) is the one advancing to the LEFT, near leg (lighter burgundy, on top) cycles back to front. Legs DO NOT match input poses, change overlap and foot positions:
Top left: dark far leg extended all the way out to the left heel skimming ground. Lighter near thigh back to the right, near knee down with near shin folded up behind.
Top right: far knee bent with dark boot planted forward. Near foot kicks high to the rear, heel almost brushing the coat tails and the near knee pointed down. 
Lower left: dark far leg supports vertically, nearer knee drives in front overlapping the coat and nearer shin sweeps back. 
Lower right: far leg pushed straight back to the right, lighter near thigh raised and boot swinging through to the left ready to reach forward.
Hair tips and the rear coat hem should flutter a little HIGHER in the wind. Keep both hands way back behind her hips in all frames, both full extended gold swords trailing towards the right as in the source. Keep arms, face, outfit, tiny cigar, head scale, crisp black outlines, painterly cel coloring and sprite scale exactly consistent with input. A wide 16:9 2x2 PNG sprite sheet, transparent background, 4 complete sprites, visible whole inside separate quadrants with narrow transparent gutters. No speed effects, shadows, background, text, floor or borders.
```

## [val_dash_ink_a.png](../game/art/motions/v3/val_dash_ink_a.png)

输入为第一张中间稿和录像 1314 帧。

```text
Edit the first input sheet, four character sprites in a 2 by 2 grid on transparent. The SECOND image is the exact target pose and style. Redraw the woman's UPPER BODY in every cell to match the second reference frame: the near-horizontal low runner tilting hard to the left, hands STAGGERED sweeping back in two distinct directions. The new poses are for the BODY LAYER ONLY of a skeletal sprite game, both weapons are rendered separately by code. REMOVE ALL WEAPONS including the blades, hilts, grips, guards, sparkles and trails. Both hands are CLOSED BLACK LEATHER GLOVED FISTS for gripping weapons.
One burgundy-sleeved arm travels from the shoulder diagonally UP and to the RIGHT emerging ABOVE the blonde hair, elbow subtly bent, black fist clearly against TRANSPARENCY behind and HIGHER than the hat crown. The other burgundy-sleeved arm reaches BACK low at waist level over the coat tail ending in a visible black fist. Empty clenched fists. Large separation between hands, like last input. She faces LEFT, both hands are far to RIGHT of her face. Body bent nearly horizontal, chest almost to leading knee. Long flowing ash blonde hair blowing BACK to the right between her arms. Burgundy flared long tailcoat, ivory panels inside, wine trousers, ivory sole dark shoes, burgundy curled broad brim fedora, cigar, stern face, desaturated warm ivory highlights, precise heavy black ink outlines, crisp angular black shadows, simple flat cel shading as in second reference. Preserve EXACT four running leg positions from input one respectively for each cell. Same head scale and body lengths each cell. Full bodies, generous empty transparent gutters around each, one character per quadrant on a wide 16:9 sheet, no clipping. NO weapons, blades, text, floor, background, effects or speed lines. Transparent PNG.
```

## [val_dash_ink_b.png](../game/art/motions/v3/val_dash_ink_b.png)

输入为首组新跑姿和第二张中间稿。

```text
Image 1 is the edit target, the first four keyframes of an eight frame run. Draw the next FOUR animation cels in a landscape 16:9 transparent PNG sprite sheet with a 2 x 2 invisible grid. Reproduce all four of these LEFT facing poses with the opposite leg leading. Match the leg positions from image 2, especially the flying near foot and more wind-swept coat and hair. For all four keep the arms and EMPTY gloved fists as in image 1, distant arm sweeping back and upward, one fist raised above the hair, one fist lower behind her waist, NO weapon objects, hair flowing between arms. Bring the top fist a little lower and farther to right, bring the lower fist a little higher. Hair and coat flutter higher. Bring the dark far knee forward to lead, the nearer leg moves behind. Exact character consistency and scale with image 1, entire boots, coat, hair and arms contained within their respective quadrants. No weapon, no background, no shadow, no effects, no floor, no text. Transparent PNG.
```

## [val_execution.png](../game/art/motions/v3/val_execution.png)

输入为录像 1413、756、1314、1525 帧。

```text
From the four supplied frames of my character animation make exactly FOUR matching body-only sprite layers. This is a restoration with the background, effects, and swords removed for rigging. One complete isolated character per image, arrange into ONE transparent PNG square 2x2 grid sprite sheet. Follow the four source frames in order. Trace the exact leg stance, body tilt, face, cigarette, hat, coat silhouettes, and arm and hand PLACEMENT of each. Faithful to the reference poses. Keep the tiny black leather gloved fists CLOSED in the exact hand locations where the hilts would have been. The blade, all weapon parts and all the hilts will be rendered by the engine so do NOT draw weapons or handles. Retain her red and orange empty scabbards on the belt. 
TOP LEFT: first reference with back turned, head looking left over shoulder, cape thrown right and black-gloved hand back at hip. TOP RIGHT: second reference feet apart, one arm bent at the elbow so fist is by face, the other fist low and forward by waist, both on viewer's left as shown. LOWER LEFT: third reference, the deep low horizontal sprint facing left, one hand high and one low behind her above the coat, one boot planted firmly on the ground, hair flowing behind. LOWER RIGHT: fourth reference standing straight feet apart, arm on viewer left points horizontally left, black fist extended, other on right hanging down to right. 
Keep the game's flat anime character artwork exactly, with the right-sized head and limbs and graphic crisp black ink outlines, deep burgundy long coat with cream trim and gold buttons, black flat shadows, lighter ash-blonde long hair and curled burgundy hat and green eye. Ensure completely transparent gaps between all four subjects. No blades, handles, other figures, lettering, crosshair, extra accessories, glow, sparks, shadows or ground. Fill each quadrant of a square composition with one complete body, with 6% margin.
```

## [val_execution_b.png](../game/art/motions/v3/val_execution_b.png)

输入为第一张处置图集与录像 1420、1462、1494、1209 帧。

```text
Make a single 2x2 square fighter sprite sheet, four full separate sprites facing LEFT, on true transparent background. Edit image #1, maintain the exact character proportions, style, palette and closed black-gloved fists of #1. Redraw the 4 poses from the NEXT four images respectively for this same woman. Only draw the body layer. Remove all swords and hilts, aura, trails, floor, magic circles, numbers or speed lines. The gloved hands must be visible in the same locations, closed as if gripping handles. The game engine will add swords separately. 
Top left: Like #2, deep sprint facing left with bent rear elbow high over her head and one closed gloved fist elevated above the hat, other out behind at waist height, leading knee bent, rear foot pushing off, one foot touching ground. Top right: exactly like #3, spinning low downward sweep with both feet wide apart on the ground. Head tilted down. One fist near front knee, other reaching lower towards ground, cape thrown upward behind her. Bottom left: like #4, one leg straight planted, one knee tucked up, torso twisted looking back over left shoulder while gloved fist extends to right at chest height, cape flowing to left. Bottom right: like #5, low power thrust toward LEFT. Forward arm and closed empty gloved fist extended as far to the left as possible, parallel to ground, face right above extended arm. Rear arm back, hair and coat stream off to right. Leading leg in front bent with foot firmly on ground and rear leg stretched out to right behind her. 
Crisp angular flat cel shaded coloring, ink outlines like #1, her same coat and burgundy curled hat and cigar. Each full body fits in its quadrant with small transparent border around it, same character scale. Transparent PNG. ABSOLUTELY NO WEAPONS or objects held in her fists.
```
