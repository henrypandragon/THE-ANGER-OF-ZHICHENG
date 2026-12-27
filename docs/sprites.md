# 角色差分与绘制检查

[瓦伦希娜动作总览](../preview/fighters/brass/atlas.png) · [宇智波佐助动作总览](../preview/fighters/volt/atlas.png)

两个角色各使用 18 张战斗小人动作差分。瓦伦希娜按用户上传的待机、交叉格挡、疾跑、后仰四张原图改绘。宇智波佐助按上传的持剑、突进、结印、架剑四张原图改绘，详见[动作说明](sasuke.md)。

## 动作与锚点

| 序号 | 用途 | 绘制检查 |
|---|---|---|
| 00–05 | 待机、准备、格挡、出手、回收、归位 | 帽檐与手套轮廓、双刃交叉点、护手和剑尖位置 |
| 06–11 | 疾跑、换步、跳跃、受击、上挑、低扫 | 步态交替与脚底高度，蹲下、跃起时的重心 |
| 12–17 | 蓄势、横斩、反斩、突刺、空劈、终结 | 轮廓、武器朝向、动作衔接 |

每张单帧 PNG 的画布为 1060 × 590，统一原点为 (530, 550)。动作序号从 0 开始。独立帧只用于检查或二次创作，游戏按图集取帧，无需把这些独立 PNG 随测试程序分发。

- 瓦伦希娜面朝左。保留宽檐帽、遮眼发束、海绿眼睛、烟棕雪茄、酒红分片大衣、金属扣与米白内衬、黑手套、棕鞋浅色底及橙红双鞘。图集使用原绘制颜色，战斗状态染色由表现层临时叠加。
- 以角色站高为基准对照武器比例，保留扳机护手、黄铜转轮、长直剑和弯刀。出手姿势 03 的长剑在单帧中从护手附近延伸到尖端约 244 像素，约为站高的 51%。横斩和前刺改用宽幅取景，兼顾两把金刃。
- 站姿与交叉格挡来自同一份原始图集。出手与移动由单独的宽幅图集补足。个别角度的脸部、衣纹、佩件和部分刀纹是重绘细节，和原图有差异。
- 宇智波佐助与瓦伦希娜的原图均向左。游戏按朝向镜像，全身、衣摆和武器同步翻转。

## 工程接入

`Actors.draw_actor(surface, pack, cel, at, zoom, facing, tint)` 按配置选择纹理、原点与方向。左右翻转只改变显示朝向。配置中 `regions` 优先于等分图格，允许为长剑、飘带等跨度大的动作提供独立取景框。其余动作使用 `body`、`extra`、`melee` 的六格图集及其原点。首张原图的透明底有微弱残留，运行时仅首次使用时剔除透明度低于 54/255 的像素并缓存纹理。

源图放在 `game/art/motions/`。瓦伦希娜使用 `valencina.png`、`valencina_extra.png`、`val_fire.png`、`val_edges.png`、`val_air.png`。宇智波佐助使用五张以 `sasuke_` 开头的透明图集。

在项目根目录通过 PowerShell 运行以下命令可重新导出 36 张透明 PNG 及两张总览。需要图形渲染器。脚本会检查边界和脚底，警惕整体位移及异常图层。

```powershell
& '.\.tools\godot-4.8\Godot_v4.8-stable_win64_console.exe' --path game --audio-driver Dummy --resolution 512x288 --script res://tests/art_test.gd --quit-after 400
```

## 绘制记录

以下保留美术迭代历史。`volt_melee`、`volt_guard`、`thrust` 属于早期练习素材，已从发行包排除。

使用内置 ImageGen，以透明背景输出。现有动作表来自前期制作。以下为本轮新增图集的原始提示词。宽幅动作的参考稿仅在制作时使用，未进入角色包。

### volt_melee.png  ·  参考 thrust.png

Use case: stylized-concept. Adapt the provided sprite reference of a single fighter into a follow-up 2D combat animation atlas, EXACTLY SIX separate full body sprites of the same fighter. 1536x1024 transparent background PNG. THREE equal columns by TWO equal rows; each sprite fits inside its own invisible 512x512 square, centered, even if you must scale down the sprite to accommodate weapons. Never crop ANYTHING: leave 25px clear transparent margins around EACH pose. No overlapping panels, no grid marks, no ground shadow, no setting, no trails, no lettering, no sparks, no effects. Strictly lock the character model, face proportions, vivid full paint palette, line weight, crisp sharp contours, cel shading and pen details of the reference material, extreme attention to all details. Match the reference combat sprite's head:body ratio. Weapons must maintain their length from panel to panel. All full bodies in profile facing the same direction, feet near bottom of each cell. No separate weapons or extra figures. All SIX sprites face SCREEN RIGHT. The fighter wears the exact same black mask, short cropped jacket over dark top, violet raised collar, belt, gloved hand, knee pads and strapped boots with little gold belts, ivory baggy trousers, dark umber skin, golden eyes, spiky ivory hair with one violet streak. Keep proportions and outfit identical to the reference. In the near hand carries only one straight single-edged silver blade with a black and purple hilt, the length of the blade is a bit shorter than half of the character's full standing height. The sequence has these six very distinct poses.
TOP LEFT: preparing to attack, lowered center of gravity, look straight ahead, elbow bent, drawing back the weapon in a taut windup near the hip, feet apart.
TOP MIDDLE: a powerful wide horizontal forehand cut at waist height with the long blade fully extended in front of the fighter, side silhouette, front knee bent.
TOP RIGHT: a reversed backhand slash, show the fighter's back in twisting three-quarter pose with the head turned to face the target, the blade arcing upwards slightly above shoulder height.
BOTTOM LEFT: decisive low, forward fencing lunge, arm fully extended in front of the chest, sword pointing horizontally at the opponent, back leg extended, deep knee bend. Keep entire sword tip inside panel!
BOTTOM MIDDLE: aerial downstrike! Both knees tucked mid-air, head facing diagonally forward, attacks downward at a 45 degree angle with weapon.
BOTTOM RIGHT: finishing pose, feet apart upright, sharp gaze, holding weapon out in front of forehead in a dramatic final salute, blade pointing skyward.
Remember six distinct small isolated figures, all complete, entire weapons inside the corresponding cell, no backgrounds.

### val_rapier.png  ·  参考 valencina.png

Use case: stylized-concept. Adapt the provided sprite reference of a single fighter into a follow-up 2D combat animation atlas, EXACTLY SIX separate full body sprites of the same fighter. 1536x1024 transparent background PNG. THREE equal columns by TWO equal rows; each sprite fits inside its own invisible 512x512 square, centered, even if you must scale down the sprite to accommodate weapons. Never crop ANYTHING: leave 25px clear transparent margins around EACH pose. No overlapping panels, no grid marks, no ground shadow, no setting, no trails, no lettering, no sparks, no effects. Strictly lock the character model, face proportions, vivid full paint palette, line weight, crisp sharp contours, cel shading and pen details of the reference material, extreme attention to all details. Match the reference combat sprite's head:body ratio. Weapons must maintain their length from panel to panel. All full bodies in profile facing the same direction, feet near bottom of each cell. No separate weapons or extra figures. All SIX sprites face SCREEN LEFT. Create an updated version of the reference sheet. Preserve EXACTLY THE SAME CHARACTER, her authentic long olive ash blonde bangs covering one eye, the narrow pale sea-green eye beneath the broad maroon hat with curved peak, small brown cigar, cream collar, round gold pin, high-waisted pants, gold piping and buttons of the dark burgundy split tailcoat with ivory inner lining, pointed shoes with white soles. 
The previous draft shows a revolver without a blade in bottom left. CORRECT THE WEAPONS. Both weapons are long swords with gold, thin, diagonally ribbed blades: a gently curved sabre sheathed in an orange scabbard and a straight rapier from a deep red scabbard, with a brass revolver cylinder MOVED TO THE SWORD GUARD, like a golden blade which extends from its hilt by 52% of her height, no firearm or separate gun barrel. Need to see the ENTIRE BLADE protruding from the guard at all times especially during the BOTTOM LEFT LUNGE and recoil in BOTTOM CENTER. Always keep that full sword in the same hand. No guns. Enlarge panels to accommodate the long swords by making fighters a bit smaller, keep all six entire weapons IN the panels. 
TOP LEFT: same standing idle stance as reference with both hands on hips and both swords sheathed on her left.
TOP MIDDLE: one straight blade held out to the left at waist height, legs braced, second sword still sheathed.
TOP RIGHT: exact same crossed double golden swords in X in front of her face as reference. 
BOTTOM LEFT: full fencing lunge with the straight golden sword pointed out fully towards the LEFT in front of torso, with brass revolver-cylinder crossguard, and the other sword behind. Absolutely keep both blades distinct. 
BOTTOM MIDDLE: recoil looking back, raising the entire rapier upwards at 45 degrees, extending the curved saber downward. 
BOTTOM RIGHT: recovery, both eyes closed returning swords into sheaths. 

### val_fire.png  ·  参考 val_rapier.png

Use case: stylized-concept. Make a new TRANSPARENT PNG 2D game sprite atlas following the reference character. FOUR FULL-BODY isolated fighters only (same woman four times, different poses), 2 across, 2 down. WIDESCREEN landscape image 16:9 2048x1152 transparent, each quadrant an equally sized WIDE RECTANGLE. Drop the two left columns from reference and re-compose. No background, ground shadows, no motion, no effects. No text, no numbers, no grid or separators. Leave 25px empty margins around each isolated fighter and weapon. Center all FOUR complete figures individually in their quadrant. Do not crop blades, hems, hats or feet. All four facing SCREEN LEFT. The woman should fit into each rectangular quadrant with her entire extremely long weapons fully visible. 
CRITICAL WEAPONS: Correct the previous draft's daggers. The swords are both LONG, both the LENGTH OF HER WHOLE LEG from her belt down to her shoe, from grip to point the length is about 60% of her entire standing height. See the top right crossed swords in the reference, match these yellow-gold blades and proportions! ONE straight gold rapier with a revolver cylinder attached to its guard and long golden blade extending beyond this small dark brass cylinder; ONE gently curved gold katana. Each blade has distinctive diagonal thread engravings, fine black outline and realistic sharp point. No guns. Only two swords, one in each hand. Both dark red and vivid orange sheaths dangling behind her hips are empty, no extra handles sticking out of them.
Match exactly the 2D anime game sprite art in reference. Keep exact recognizable face with sharp half-closed pale sea-green eye under the wide maroon hat with curled peak and cream trim, long pale olive ash-blonde side parted hair over one eye. Small brown cigar. Keep high-waisted wide dark burgundy trousers, calf-length wine split coat over them with cream trim and gold buttons, ivory lining in grey folds, golden pin, pointed cream collar, dark gloves, brown pointed shoes with ivory thin soles. Same ink-black crisp lineweight and natural range of color and fine details. Dynamic eight-head? NO: the chibi-ish proportion MUST match reference exactly, FOUR heads tall. Preserve the same size of heads in all quadrants.TOP LEFT: takes aim, standing braced slightly crouching holding long rapier from her stomach belt pointing directly LEFT, the other long curved sabre in her other hand backward pointing down right.
TOP RIGHT: SCREEN LEFT fencing lunge to fire, bent knee and braced rear leg, front arm stretched out fully in front pointing the revolver-hilt RAPIER fully horizontally to the LEFT with a blade as long as the height from her hip to her foot. Other hand extended back, saber pointing diagonally towards the lower right.
BOTTOM LEFT: leaning back standing after shot, recoil, rapier arm fully extended up towards upper LEFT (long straight gold sword), second long curved sabre angled down toward LEFT near her knees. Billowing long hair.
BOTTOM RIGHT: finishing salute, one arm holding the long rapier high up with blade pointing diagonally to the upper left and the other arm holding curved gold blade behind down to the lower RIGHT. Preserve TWO very LONG swords and cigar.

### val_edges.png  ·  参考 val_rapier.png

Use case: stylized-concept. Make a new TRANSPARENT PNG 2D game sprite atlas following the reference character. FOUR FULL-BODY isolated fighters only (same woman four times, different poses), 2 across, 2 down. WIDESCREEN landscape image 16:9 2048x1152 transparent, each quadrant an equally sized WIDE RECTANGLE. Drop the two left columns from reference and re-compose. No background, ground shadows, no motion, no effects. No text, no numbers, no grid or separators. Leave 25px empty margins around each isolated fighter and weapon. Center all FOUR complete figures individually in their quadrant. Do not crop blades, hems, hats or feet. All four facing SCREEN LEFT. The woman should fit into each rectangular quadrant with her entire extremely long weapons fully visible. 
CRITICAL WEAPONS: Correct the previous draft's daggers. The swords are both LONG, both the LENGTH OF HER WHOLE LEG from her belt down to her shoe, from grip to point the length is about 60% of her entire standing height. See the top right crossed swords in the reference, match these yellow-gold blades and proportions! ONE straight gold rapier with a revolver cylinder attached to its guard and long golden blade extending beyond this small dark brass cylinder; ONE gently curved gold katana. Each blade has distinctive diagonal thread engravings, fine black outline and realistic sharp point. No guns. Only two swords, one in each hand. Both dark red and vivid orange sheaths dangling behind her hips are empty, no extra handles sticking out of them.
Match exactly the 2D anime game sprite art in reference. Keep exact recognizable face with sharp half-closed pale sea-green eye under the wide maroon hat with curled peak and cream trim, long pale olive ash-blonde side parted hair over one eye. Small brown cigar. Keep high-waisted wide dark burgundy trousers, calf-length wine split coat over them with cream trim and gold buttons, ivory lining in grey folds, golden pin, pointed cream collar, dark gloves, brown pointed shoes with ivory thin soles. Same ink-black crisp lineweight and natural range of color and fine details. Dynamic eight-head? NO: the chibi-ish proportion MUST match reference exactly, FOUR heads tall. Preserve the same size of heads in all quadrants.TOP LEFT: slashing to the left at hip height with a very long curved blade. Project it horizontally fully extended towards screen left; the other hand behind her holds the long straight rapier pointing outward to right. Wide powerful stance.
TOP RIGHT: backhand upward slashing to left with the long CURVED blade while twisting her torso, looking back over the shoulder towards the viewer left. The other blade trails to the right.
BOTTOM LEFT: astounding deep lunging thrust, body nearly horizontal, slashes strongly to the left with both blades pointing forward to the LEFT parallel to each other. Face in profile, bent knee, rear leg straight behind. Hair sweeps out to the right. Are both blades as long as her legs? Make them long.
BOTTOM RIGHT: air attack, leaping up tucking both knees up, head and shoulder leaning to the left, strikes down with the long rapier angled out to the LOWER LEFT, other hand holding katana behind to the right. 
Remember four full bodies, long blades extending out into that horizontal space!

### val_air.png  ·  参考 val_rapier.png

Use case: stylized-concept. Make a new TRANSPARENT PNG 2D game sprite atlas following the reference character. FOUR FULL-BODY isolated fighters only (same woman four times, different poses), 2 across, 2 down. WIDESCREEN landscape image 16:9 2048x1152 transparent, each quadrant an equally sized WIDE RECTANGLE. Drop the two left columns from reference and re-compose. No background, ground shadows, no motion, no effects. No text, no numbers, no grid or separators. Leave 25px empty margins around each isolated fighter and weapon. Center all FOUR complete figures individually in their quadrant. Do not crop blades, hems, hats or feet. All four facing SCREEN LEFT. The woman should fit into each rectangular quadrant with her entire extremely long weapons fully visible. 
CRITICAL WEAPONS: Correct the previous draft's daggers. The swords are both LONG, both the LENGTH OF HER WHOLE LEG from her belt down to her shoe, from grip to point the length is about 60% of her entire standing height. See the top right crossed swords in the reference, match these yellow-gold blades and proportions! ONE straight gold rapier with a revolver cylinder attached to its guard and long golden blade extending beyond this small dark brass cylinder; ONE gently curved gold katana. Each blade has distinctive diagonal thread engravings, fine black outline and realistic sharp point. No guns. Only two swords, one in each hand. Both dark red and vivid orange sheaths dangling behind her hips are empty, no extra handles sticking out of them.
Match exactly the 2D anime game sprite art in reference. Keep exact recognizable face with sharp half-closed pale sea-green eye under the wide maroon hat with curled peak and cream trim, long pale olive ash-blonde side parted hair over one eye. Small brown cigar. Keep high-waisted wide dark burgundy trousers, calf-length wine split coat over them with cream trim and gold buttons, ivory lining in grey folds, golden pin, pointed cream collar, dark gloves, brown pointed shoes with ivory thin soles. Same ink-black crisp lineweight and natural range of color and fine details. Dynamic eight-head? NO: the chibi-ish proportion MUST match reference exactly, FOUR heads tall. Preserve the same size of heads in all quadrants.TOP LEFT: Looking up she jumps in the air to the left, knees tucked behind her, torso raised, one arm extending the long curved blade straight above her head in preparation for a falling strike, and second arm with the long rapier pointing behind her at an angle to the right. Keep BOTH swords long, legs not touching ground.
TOP RIGHT: Strong rising slash upwards while feet planted on ground and STEP to the left, long curved sword tracing up and out to the upper left of image, second arm gripping the other rapier branching down and behind her to the right.
BOTTOM LEFT: Low sweep nearly kneeling on ground, leading arm reaches out with that long golden saber aimed out slightly down left, rear arm with golden rapier held backwards. Feet on ground.
BOTTOM RIGHT: Steady windup pose for attacking, feet comfortably apart in semi-crouch, one hand gripping the golden crossguard rapier near her face and the very long rapier blade running diagonally up left aimed at the upper left, curved saber held at waist extending behind. 
Remember TWO very long swords in each shot. Original rigged character, no changes of visual design. Four poses, two per row, no background!

### volt_guard.png  ·  参考 thrust.png

Use case: stylized-concept. Make a transparent game sprite atlas following the provided reference. Wide 16:9 landscape PNG, exactly FOUR separate full body figures, TWO COLUMNS TWO ROWS. Each sprite centered in its own large rectangular invisible quadrant. No lettering, no lines, NO background or glow, no UI no symbols, NO sparks, no particles, no ground shadow. Leave a thick margin of transparent empty space in all directions all around each sprite to ensure no clipping, even around weapons, hair, boots. All four same exact chibi swordsman from reference, same proportions, with big white spiky hair and one purple bang, black cloth mask, amber eyes, brown skin, cropped black short jacket with tall violet collar, tan baggy trousers, strapped combat boots. Art style must match with extremely skilful cel shading including fine black outlines, dark shadows, sharp detail and vivid range of colors. Same short straight single edged silver sword with a purple guard, black hilt. Blade length just less than half the height of the character. Only ONE blade held in the hand closest to the viewer. ALL poses facing screen RIGHT, side view. 
TOP LEFT: unmistakable blocking pose, weight low, both hands close to his chest gripping same sword, blade up across his face, angling up to the right. Tense and braced for impact. 
TOP RIGHT: planted both feet, crouches and angles the blade towards an enemy above and to the right with one arm raised, guarding his head. 
BOTTOM LEFT: Dramatic horizontal rightward slashing pose, fully extended arm swings the sword out to the right, edge angular, arm crossing right in front of the torso, cape and jacket billowing. 
BOTTOM RIGHT: Low stance as he drops to one knee, sword extended diagonally down-right with tip nearly contacting the ground, hair blown backwards.
Four figures only, identical size across all four panels.
