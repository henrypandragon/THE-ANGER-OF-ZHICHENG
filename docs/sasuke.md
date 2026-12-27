# 宇智波佐助 · 动作差分

[动作总览](../preview/fighters/volt/atlas.png) · [透明单帧](../preview/fighters/volt) · [双角色动作压缩包](../preview/fighters/战斗动作差分.zip) · [角色配置](../game/characters/volt.gd)

用户提供四张朝左的动作图。待机对应 00，压身前冲对应 06，雷光结印对应 01，架剑防御对应 02。四个姿势按原图的轮廓和着色方式重新绘制，另补 14 个动作。头发、指节、衣褶、绳结和武器透视细节与原图存在差别。序号在工程内从 00 开始，游戏的动作分解界面从 01 开始。

角色配置延用内部 ID `volt` 和既有技能、判定、数值，显示名为宇智波佐助。界面配色取雷光的浅蓝色 `#82caff`，特写使用 `res://art/menu/sasuke_cut.png`。黑发、写轮眼、高领、紫绳腰结及直刃用于识别轮廓。雷击和终结帧保留手部的小范围电光，战斗时另由表现层绘制命中特效。

## 取帧

五张透明图集位于 [game/art/motions](../game/art/motions/)。下表只列实际接入的帧，宽幅改绘前的短剑版本仍保留在相应六格图集中。

| 图集 | 尺寸 | 用于战斗的帧 |
|---|---|---|
| `sasuke_ready.png` | 1536 × 1024 | 00 待机、01 结印、02 架刃、04 后坐、05 收刀 |
| `sasuke_motion.png` | 1536 × 1024 | 09 受击、10 上挑、11 下劈 |
| `sasuke_blade.png` | 1536 × 1024 | 12 蓄力、16 空中下劈 |
| `sasuke_reach.png` | 1672 × 941 | 06 前冲、13 正手斩、14 反手斩、15 双手突刺 |
| `sasuke_stride.png` | 1672 × 941 | 03 雷击、07 跑步、08 跳跃、17 终结 |

所有图集以 `original_axis = -1` 绘制。六格图集按各自的纵向分界线取帧。10 上挑的剑尖高于下半部，取景起点向上移至 y=463。宽幅图集使用独立矩形并单独标注锚点。06 和 07 在移动时交替播放，向后伸出的剑尖在单帧画布中的最右位置分别为 x=968、966。两帧都保留完整剑身。

## 验收

在工程根目录运行以下 PowerShell 命令。图集检查需要图形渲染器。

```powershell
& '.\.tools\godot-4.8\Godot_v4.8-stable_win64_console.exe' --headless --path game --import
& '.\.tools\godot-4.8\Godot_v4.8-stable_win64_console.exe' --path game --audio-driver Dummy --resolution 512x288 --script res://tests/art_test.gd --quit-after 400
if ($LASTEXITCODE -eq 0) {
    Compress-Archive -LiteralPath preview/fighters/brass,preview/fighters/volt -DestinationPath 'preview/fighters/战斗动作差分.zip' -CompressionLevel Optimal -Force
}
```

Godot 4.8 导出两名角色的 36 张透明单帧和两张总览。按不透明度至少 64/255 统计，佐助待机轮廓为 y=70 至 y=550，共 481 像素。单帧画布 1060 × 590，原点 (530, 550)。11 下劈的剑尖落到 y=557，其余各帧最下沿均为 y=550。所有单帧均通过边界检查。

## 改绘记录

前三张图集共同参考用户上传的四张动作图，顺序为站立、前冲、结印和架剑。第四张参考前三张，最后一张参考前四张。以下是传入图像生成工具的英文提示词，均启用透明背景。

### sasuke_ready.png

```text
Edit and extend the four attached Uchiha Sasuke sprite references into one transparent 3 by 2 sprite sheet, landscape aspect 1536 x 1024, SIX separate non-overlapping FULL BODY poses of the same character. All six face screen LEFT in side/three-quarter view. Preserve the exact character design, clothes, face and angular cel-shaded drawing style of the reference images. This is a functional game sheet, exactly six isolated figures, 3 aligned columns and 2 aligned rows, each inside its own 512 by 512 invisible square with generous transparent padding on all edges. Keep every foot, hair tip and entire sword visible. No overlap, no drop shadows, no background, no ground, no typography, no numbers, no panels or borders, no separators. Black crisp contour strokes, angular ink black shadow shapes, sparing fine parallel hatching, flat clean colors. Match the proportions of reference one, slightly large head, about 4 heads tall. Keep same pale skin, narrow Sharingan red eyes, no forehead protector, spiky jet black hair slate blue highlights, light muted gray-lilac short sleeved shirt white zipper VERY tall standing collar, black wrist guards, very thick braided lavender ropes knotted on blue-grey tunic hips, charcoal-black knee pants and slate socks with open black ninja sandals showing toes, black handle katana with straight silver plain long steel blade length half standing height, no guard. No changes to age hairstyle costume colors or accessories. No magic effects except where indicated. Row one, left to right: 0 Exact pose and clothing of reference one, neutral full standing relaxed, left hand on hip, right hand carries katana diagonally down toward lower left. 1 Exact pose of reference three with two fingers raised to lips, other hand open low and glowing with tiny cyan electric arcs. 2 Exact pose of reference four, wide stance with silver sword braced horizontally across upper chest. Row two: 3 Lightning thrust, sprinting very low to the left, open hand extended forcefully forward on the left sparking with short jagged blue-white electric arcs, back arm extended behind. 4 Recoil after thrust, torso leaning slightly back, bent knees, arms drawn up to chest close. 5 Return to standing, easing straight sword down into sheath at hip with head tilted down.
```

### sasuke_motion.png

沿用上面的通用绘制要求，仅替换动作说明。

```text
Top row, left to right: 6 Exact pose and clothing of reference two, very low fast dash toward left with two finger sign at chin and long sword aloft behind, diagonal body. 7 Running left on foot with knees bent and trailing foot aloft; sword is held diagonally behind. 8 Tucked-leg jumping toward left, both sandals in the air, arms wide, sword angled left. Bottom row: 9 Impact stagger taken from left, arms flung to sides, arching backwards, head tilting back, expression of pain. 10 Upwards rising katana cut, airborne, sword extended high above his face toward upper left. 11 Finishing a heavy downward slash, low crouching and sword reaches diagonally down towards bottom-left corner.
```

### sasuke_blade.png

沿用上面的通用绘制要求，仅替换动作说明。

```text
Top row, left to right: 12 Deep bent-knees windup, grasping black hilt over shoulder for big two-handed cut, sword blade pointed up and behind his head toward upper right. 13 Long forward slicing cut, sword hand toward left and blade pointing diagonally up-left, open other hand extended behind for balance. 14 Low reverse cut with torso twisting so we can see his back and red-white fan crest, face still looking towards LEFT, leftward silver blade extended horizontally to the left at hip level. Bottom row: 15 Lunge with katana thrust, directly pointing blade far left at chest level, feet wide apart. 16 In air with legs tucked back, forcefully stabbing sword diagonally down-left with both hands clenched on the hilt. 17 Final blow crouched very low facing left, sliding past the enemy, straight sword swept behind him to right and front hand clutched in fist, small blue-white electric sparks off fist.
```

### sasuke_reach.png

```text
Reformat and slightly edit SELECTED existing Uchiha Sasuke sprites in these 3 transparent sprite sheets, a clean functional game asset to match those originals. Keep exactly the same head, short spiky black hair style, red eyes, anatomy, clothes, lavender rope belt, black wrist guards, open-toe sandals, colors, angular thick ink outlines with occasional parallel hatching and crisp flat cel shading. Keep the exact pose of each specified individual reference. Only change: EQUIP ALL FOUR WITH A FULL LENGTH LONG SILVER STRAIGHT KATANA with plain black handle and no guard. Extend all four blades to full length, as long as the large katana in the top-right sprite of the first image. The silver exposed blade alone should be as long as his shoulder to his ankle. Repeat, this is a LONG KATANA, no short knives, they must reach far across each wide frame, a gleaming straight reflective silver blade with tapered tip. 
Output a landscape 16:9 TRANSPARENT SPRITE SHEET 2 rows x 2 columns, 4 separate fully illustrated complete figures on perfectly transparent background, all facing towards screen LEFT. Allow the entire long sword blade to extend fully and keep wide clear transparent gutters between all four character sprites, all hair tips, feet and swords fully in view. No labels, typography, frames, grid lines, shadows, trails, effect lines, or floor.
Top left: Exact pose of top left character of second sheet, performing a ninja sprint low to left with two finger seal at chin, diagonal trailing leg and LONG SWORD held far behind him to right. 
Top right: Exact pose of top center character of third sheet, arm raised performing a sword swing extended left, LONG katana blade stretched diagonally toward upper-left at slight angle. 
Bottom left: Exact pose of top right character of third sheet in a low reverse cut torso twisting away so his back with a red-white fan symbol is visible, looking left, LONG horizontal silver straight katana extended to left at waist height. 
Bottom right: Exact pose of bottom left character of third sheet, lunging left with wide stance and TWO HANDS gripping long katana thrust straight horizontally to left at chest height, long blade reaches almost left edge of its individual frame.
```

### sasuke_stride.png

```text
Select four FULL BODY combat poses of Uchiha Sasuke from the supplied transparent game sheets and recompose those exact four into one TRANSPARENT SPRITE SHEET. Preserve the same indicated pose, proportions, head size, hairstyle, narrow red Sharingan eyes, muted light gray-lavender high collared shirt, black wrist-guards, lavender knotted rope belt, charcoal pants, slate socks and open-toe sandals, sharp silhouette, black hatching details, thick black contour ink, flat angular cel shading. Edit ONLY THE LENGTH OF HIS BLADE in each: in all four poses equip a LONG KATANA straight silver steel blade 275 pixels long like the sprint sprite at the top left of FOURTH sheet. The exposed silver sword on its own must be as long as his shoulder to his calf. No short swords. Full view with ALL sword tips and feet fully visible.
Landscape wide sheet 16:9 aspect, exactly TWO COLUMNS x TWO ROWS all four facing towards LEFT on screen. Put each 100% inside its own separate wide quadrant, each same figure scale. Keep clear padding at ALL sides, and full separation across sheet middle. Transparent background. NO text, labels, grid lines, dividers, ground shadows, background, or scenery.
Top left: exact bottom left pose from first sheet, LOW LEFTWARD lightning dash, open palm out towards left emitting small blue lightning arcs and sword extended far behind him to the RIGHT. 
Top right: exact top center pose from second sheet, SECOND RUNNING STRIDE to left with one planted front foot and back knee flexed as if sprinting, left screen fist at chest height, other hand carrying very LONG sword aloft behind him reaching far to upper RIGHT, almost horizontally as in fourth sheet top left sword. No lightning on runner.
Bottom left: copy top right pose of second sheet, tucked legs midair leap, sword arm stretched far out towards left, with very LONG sword blade pointed diagonally left-down, open free hand spread out to right for balance. No lightning on jumper.
Bottom right: copy bottom right pose of third sheet, final strike sliding low crouch forward with both feet on ground, closed fist towards left with blue sparks, and LONG silver blade extended backwards to the right past his back foot.
```

