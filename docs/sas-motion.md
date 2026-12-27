# 佐助连续动作

[动作配置](../game/characters/sas_motion.gd) · [图集目录](../game/art/motions/v3/)

九张透明图集各为 1672 × 941。五组连续动作共收录 35 个独立姿势，均朝左。以用户上传的四张佐助差分为造型依据，绘制时使用已改绘的 `sasuke_ready.png`、`sasuke_reach.png` 和 `sasuke_stride.png` 统一发型、头身比、高领、腰绳和直刀。未直接复用旧动作中的裁片。

## 动作与接触点

表中序号从 0 开始。剑尖坐标是从朝左的脚底锚点量出的近似偏移，已计入帧比例，向右为正 X，向下为正 Y。可用于调整火花和刀光位置。碰撞判定使用战斗逻辑规定的范围。

| 动作 | 帧数 | 首次接触 | 当帧剑尖偏移 | 动作节奏与剑路 |
|---|---:|---:|---|---|
| `walk` | 8 | — | — | 前脚跟接地 → 屈膝缓冲 → 支撑腿经过重心 → 后脚蹬离 → 双脚腾空 → 另一脚落地 → 屈膝收腿 → 提膝换步。剑尖始终拖在身后。 |
| `slash` | 7 | 4 | (−491, −273) | 双手低持，跨步提刀至肩后，过顶后斜向左上。4 横过胸口，5 压向左下，6 低身收刀。 |
| `reverse` | 8 | 3 | (−407, −17) | 扭腰把剑送向右后，压低身位。3 从左下贴地切入，4 横过腰间，5–6 向左上挑起，7 转回正面架刃。 |
| `cross` | 8 | 3 | (−503, −198) | 结印、压身、带电拔剑。3 向左水平突进，4 略抬刃，5 压低掠过脚踝，6 扶地转身，7 收剑入鞘。 |
| `air` | 4 | 2 | (−404, +29) | 屈膝起刀，举过头顶，2 朝左下劈，3 继续翻身下压，剑尖伸至锚点下方约 65 像素。 |

## 切片与检查

`CLIPS` 每帧依次包含图集纹理、图集内矩形、同一图集内的锚点、比例、原画朝向。比例只用于统一绘制大小。站立帧的发尖至鞋底约 470 像素。朝向为 −1，镜像时 X 偏移也应反向。

- 用独立矩形保留跨格的武器和电弧。例如 `cross[3]` 的剑尖延伸到原图 x=793，按宽度平分会切掉约 43 像素。取景从 x=766 开始。
- `walk[4]` 腾空时保留距地约 41 像素的间隔。其他跑姿的最低点均对齐地面。双脚离地、空劈向下延伸的剑尖，以及 `cross[6]` 中略低于鞋底的手掌，都保留动作需要的偏移。
- 逐帧按 Alpha ≥ 32/255 取轮廓，35 个矩形的最小留白为 6 个像素，四周边缘最大 Alpha 为 1/255。全部裁切均在图集范围内。
- `sas_slash_b.png` 右下角的备选回收姿势出现多余的手部，已从播放序列排除。斜劈用第 6 帧近地收势结束。绘制时对手势、绳结和不同角度的刀身长度作了调整。

## 图集与提示词

图集按左上、右上、左下、右下排列。除斜劈第二张只取前三格外，均使用四格。以下各段与共同要求拼接后用于图像生成，启用透明背景。

### 共同要求

```text
Edit the attached Uchiha Sasuke game sprite sheet references to create FOUR NEW consecutive frames of animation. This is one wide transparent 16:9 PNG, FOUR isolated full body figures each confined COMPLETELY inside one quadrant, a strict 2 columns by 2 rows grid, each cell wider than tall. No images touching, at least 30px of fully transparent padding between each silhouette and the edges of its quadrant, including all sharp katana tips, fingers, every hair tip and sandal. All figures at EXACTLY same size throughout. Absolutely no labels, letters, numbers, frames, lines, floor, shadows, background, auras, speed lines or effects unless specified. Each character faces screen LEFT, viewed in profile, his nose points towards the left edge of the canvas. Do not mirror him between frames. Crisp detailed flat anime cel shading with thick black contour outlines, sharp angular black shadows and sparing tiny black hatch strokes. Preserve the precise same appearance and 4-head-tall proportions as attached sprites. Spiky black hair with slate gray highlights, red eyes, no forehead protector, pale skin, light grey lavender short sleeve jacket with tall standing collar and white zipper, large thick braided purple rope belt tied over a blue-grey tunic, dark charcoal knee pants, black wrist guards, dark olive shin wraps, open-toed black ninja sandals. Only ONE straight silver long katana with a plain black handle per frame. Full exposed silver blade length is FROM SHOULDER TO CALF, 60 percent of standing height, approx TWO AND A HALF head lengths. Sword is rigid and perfectly straight. Never shorten to a dagger, no blade on the scabbard. Shoulder, waist and leg angles must evolve between poses; draw four distinct silhouettes matching exact directions.
```

### [sas_walk_a.png](../game/art/motions/v3/sas_walk_a.png)

```text
The scene is a true side-view RUN CYCLE to the LEFT with a steady 30 degree lean, head low, knees bending. Back hand holds blade BEHIND stretching far out horizontally to the RIGHT like top-left of second reference. The blade never points left. Front empty arm pumps forward. Clearly show both shoes and both knees in every frame and which leg is on ground. No effects. Upper left - FIRST GROUND CONTACT: visible nearer leg takes a long step far toward LEFT heel just touching the ground, back leg fully stretched to the right with bent foot slightly airborne. Front hand clenched in a fist at chest level. Upper right - COMPRESSION: very low torso, near leg now deeply bent right below hip, sole planted flat, back knee bent and kicked up far behind on right with raised rear foot. Lower left - PASSING: torso rises, near leg straight, extended down vertically and supporting hip on the toes, back knee bent 90 degrees and passing forward UNDER TORSO with its raised foot behind, front elbow bent near ribs. Lower right - TAKE OFF: torso tilts forward, lead knee driven far UP and LEFT toward chest, foot tucked under thigh. Nearer straight leg stretches down-right pushing off with only its toes barely touching ground, free hand outreaching left with two fingers in a seal.
```

### [sas_walk_b.png](../game/art/motions/v3/sas_walk_b.png)

```text
The scene is a true side-view RUN CYCLE to the LEFT with a steady 30 degree lean, head low, knees bending. Back hand holds blade BEHIND stretching far out horizontally to the RIGHT like top-left of second reference. The blade never points left. Front empty arm pumps forward. Clearly show both shoes and both knees in every frame and which leg is on ground. No effects. The near leg and far leg exchange positions in this cycle. The hand on screen left makes the two-finger sign in front of chin. Upper left - FAST FLIGHT: body almost horizontal, both feet completely airborne, leg closest to viewer extended FAR to the RIGHT straight and horizontal, the opposite knee high and forward to the LEFT with shin folded back tightly. Upper right - LANDING: far leg extends directly forward-left to touch heel on ground, near thigh back, near knee bent with trailing foot raised beside hip. Lower left - LOW STANCE: far leg planted firmly underneath torso with bent knee, shin vertical, near leg lifted with heel tucked tight up under butt, its knee pointing down towards floor. Lower right - OPPOSITE SWITCH: chest rising upright, leg closest to viewer lifts HIGH towards the LEFT with knee level with waist, folded foot tucked directly below knee. Opposite leg straight reaching BEHIND him towards right and DOWN, pushing off ground on tiptoes.
```

### [sas_slash_a.png](../game/art/motions/v3/sas_slash_a.png)

```text
One overhead downward diagonal power slash sequence towards screen left. A single very long straight silver blade with a black hilt. Use two hands clasped one following the other on the SAME hilt. Across these 4 frames change the sword ANGLE in an arc and step forward, bending the legs. Do not repeat any pose. Upper left - guarded forward posture straight legs, hands held low near front thigh and blade diagonally DOWN-LEFT in front like neutral stance. Upper right - draws the blade back with bent knees and hips twisted, hands raised next to his EAR, long blade pointing directly BACKWARDS towards RIGHT over shoulder, eyes on left. Lower left - lifting BOTH arms high OVER HEAD, blade now angled diagonally UP-RIGHT from his raised hands, front foot stepping towards left. Lower right - start of downward swing as he steps left, both fists held high just in front of forehead driving sword now up FORWARD TOWARDS THE UPPER LEFT at a steep angle. Include entire sword tip and feet, even in overhead poses.
```

### [sas_slash_b.png](../game/art/motions/v3/sas_slash_b.png)

```text
One overhead downward diagonal power slash sequence towards screen left. A single very long straight silver blade with a black hilt. Use two hands clasped one following the other on the SAME hilt. Across these 4 frames change the sword ANGLE in an arc and step forward, bending the legs. Do not repeat any pose. Upper left - First contact, long lunge facing LEFT, both hands extended ahead towards the left at chest height gripping the same black hilt and long blade cuts out HORIZONTALLY far LEFT at neck level. Upper right - Driving through it, head lower, wider stance, arms stretched, both hands near front knee and blade angled DOWN-LEFT at 35 degrees, tip near ground. Lower left - At lowest crouch, completely folded forward, front knee bent deeply and rear leg stretched behind, sword carried at the end of the sweep almost horizontal LEFT along ground just above the toes. Lower right - Recovery, torso rising chest straight and front knee still bent, sword being pulled back up to chest, long blade angled up LEFT slightly diagonally into a guard posture and rear elbow flared behind him.
```

### [sas_reverse_a.png](../game/art/motions/v3/sas_reverse_a.png)

```text
A SINGLE-HANDED RISING REVERSE SLASH executed in a rising arc from very low on the left upwards toward high on the left as he twists back. Only ONE hand on the hilt. The free hand always visibly open, swept out to the RIGHT as a counterbalance. He turns his BACK halfway towards us revealing the RED and WHITE FAN crest on the back of his gray shirt, like bottom left sprite of second reference. Face still looks LEFT in profile over shoulder. Two legs and 2 arms. Top left - Preparation step, his stance broad, eyes left and torso turning partly away from us, sword arm pulled back toward RIGHT hip with blade parallel to ground pointed RIGHT behind him, offhand open in front. Top right - Hips fully coiled, his stance very low with front knee bent and rear leg trailing, sword now low down near belt, blade pointing diagonally DOWN RIGHT behind him, sword arm sweeps through. Bottom left - Beginning rising cut, he is crouching down on one knee and his head is LOW, blade now directly out in FRONT pointed LEFT skimming close to the ground, hand near left ankle. Bottom right - Contact: strongly extending his low sword arm toward LEFT, blade angled slightly DOWN LEFT, blade tip very close to the ground, low stance but now starting to rise.
```

### [sas_reverse_b.png](../game/art/motions/v3/sas_reverse_b.png)

```text
A SINGLE-HANDED RISING REVERSE SLASH executed in a rising arc from very low on the left upwards toward high on the left as he twists back. Only ONE hand on the hilt. The free hand always visibly open, swept out to the RIGHT as a counterbalance. He turns his BACK halfway towards us revealing the RED and WHITE FAN crest on the back of his gray shirt, like bottom left sprite of second reference. Face still looks LEFT in profile over shoulder. Two legs and 2 arms. Top left - Horizontal part of the rising strike. Broad low stance, extended arm and blade HORIZONTAL toward far LEFT at WAIST level, as in second reference bottom left. Top right - RISING SLASH, less bent knees, very long blade tilting up LEFT from the arm stretched out in front of the chest. Bottom left - End of rising cut. Torso straightened and arching slightly backwards to the right as he looks left. His sword hand raised ABOVE HEAD, long blade pointing diagonally up left at a shallow angle. Both feet planted. Bottom right - Recovery. Feet coming closer together, one foot stepping inwards, back to three-quarter front view facing left. Arm bringing sword down across the chest toward LEFT defensively. Free hand open palm underneath. No third hand.
```

### [sas_cross_a.png](../game/art/motions/v3/sas_cross_a.png)

```text
LIGHTNING QUICK DRAW assasination iaido technique. Body leans LOW facing left as he darts FORWARD to LEFT. EXTREMELY IMPORTANT: small amount of precise white-blue electric sparks coiling around weapon near wrist ONLY, never obscuring body, no speed lines or effect trails. Black straight scabbard extends toward back RIGHT from hip. Wielder of one very LONG straight black-hilted silver blade. FOUR different poses evolving from still concentration to a flash of lightning through the opponent. Top left - Standing three quarter facing left. Eyes closed in concentration. Sword is still IN SHEATH black sheath right of belt, his sword hand rests on the handle at the hip while the free hand raised in two finger seal near mouth, spark at hilt. Top right - Dips into a crouch, hand reaching to grasp hilt near waist, other hand on sheath. Knees low bent and ready to launch, head tilted up looking intensely left, blue sparks around sheath at waist. Blade not drawn yet. Bottom left - EXPLOSIVE acceleration, body arched forward nearly horizontal, one knee almost on ground, rear leg straight, begins drawing the silver blade halfway out of its black sheath TOWARDS LEFT from belt level with fist clutched tight on handle, bright sharp little arcs of blue sparks around hilt at waist. Bottom right - POWER STRIKE, fully extended, very wide low lunge, leading arm now stretching straight to LEFT with blade pointing horizontally far LEFT at the level of ribs in a flashing iaido draw-cut. Free arm extended behind towards RIGHT and fingers open. Small blue sparks around the hilt.
```

### [sas_cross_b.png](../game/art/motions/v3/sas_cross_b.png)

```text
LIGHTNING QUICK DRAW assasination iaido technique. Body leans LOW facing left as he darts FORWARD to LEFT. EXTREMELY IMPORTANT: small amount of precise white-blue electric sparks coiling around weapon near wrist ONLY, never obscuring body, no speed lines or effect trails. Black straight scabbard extends toward back RIGHT from hip. Wielder of one very LONG straight black-hilted silver blade. After the powerful lightning sword slash, he leaps through and slows into the final finishing stance. Top left - He thrusts the unsheathed silver long blade toward LEFT in front of him, tip angled slightly UP-left, head and shoulders down low, legs far apart sliding in a lunge, rear free arm pulled behind him. Bright compact white-blue lightning crackles around blade, clean effect like first reference. Top right - Follow-through slash past opponent, extremely low to ground with front bent knee against chest and back leg straight behind, blade angled left a little down, extended in the foreground parallel to ground at ankle level. Light blue electric sparks at sword hand. Bottom left - Slide ending after the strike, one knee ON ground in kneeling pose, torso twisted so back with red-and-white fan crest partly visible while face still looks LEFT, sword arm swept out behind him to RIGHT with blade extended far to RIGHT. A few blue sparks. Bottom right - Recovery, calmly stands upright and straight facing left with eyes closed, placing the sword BACK into its sheath over right hip, hand on sword hilt in front of stomach. Faint final blue sparks at wrist.
```

### [sas_air.png](../game/art/motions/v3/sas_air.png)

```text
An aerial downward jumping blade slash sequence attacking the ground below and to the LEFT. Always show both feet tucked, body in different aerial acrobatic positions in mid air, feet never standing on any surface. Both hands clasped tightly one after the other around the katana hilt. Each pose different, feet aloft and knees tucked behind. Top left - Ascending with bent legs tucked to right, upper body upright and looking left-down, both hands by shoulder and sword stretched out behind head pointing RIGHT. Top right - Crest of jumping arc, knees both brought up toward chest as torso curls, arms raised HIGH OVER HEAD bringing sword in a forward strike, blade diagonally angled UP LEFT. Bottom left - Dive attack, bent at waist, both hands in front of him, forcefully cleaving towards the LOWER LEFT corner with BOTH FEET trailing higher in midair to RIGHT, long blade at a shallow downward-left diagonal. Bottom right - Final overhead smash, bent deep with head down, knees tucked back and above waist like a somersault half flip, both hands driving the sword steeply DOWN LEFT towards bottom of cell and blade tip LOWEST point, below the feet. Keep full sword tips visible, clean transparent background, no motion or energy effects.
```
