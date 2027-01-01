// The front and the tail end of Rampback: two walls that run out into the brow, a head on a neck, a mouth, an eye in its socket, a claw over the ball.
const K = require('./kit.cjs'), N = require('./nest.cjs'), { layer } = K, { P, ink, T, ctx, part, fill, line, cut, tube, hull } = N, { sin, cos, PI } = Math, { outline } = require('./elegs.cjs');
const B = T.basalt, LIT = '#ab9f8d', EDGE = '#8d8274', DARK = '#1b1715', S = { sharp: 1 };
const LOWT = ['#1a1614', '#2a2521', '#4a443d', '#655c52', '#8a8073'];
// The two walls of the chute and the two sides of the forehead are one skin each. They are drawn by the rig, every frame, because their front end bends with the head.
const FARW = [[128, 944, 1], [150, 896], [210, 856], [320, 806], [430, 744], [560, 652], [700, 540], [830, 470], [980, 450], [1120, 520], [1080, 590, 1], [960, 570], [830, 580], [690, 660], [540, 780], [400, 866], [300, 908], [200, 940]];
const NEARW = [[112, 952, 1], [138, 918], [200, 892], [300, 858], [400, 814], [540, 726], [690, 612], [830, 530], [960, 516], [1080, 546], [1150, 604], [1216, 668, 1], [1080, 656], [960, 642], [840, 650], [700, 730], [570, 830], [490, 888], [428, 918], [372, 920], [306, 926], [250, 946], [206, 968], [160, 970]];
function collar() {
    // where the shell ends and the neck begins: the only seam between them
    layer('collar'); part([[590, 800, 1], [520, 838], [484, 886], [468, 940], [482, 988, 1], [520, 972], [566, 940], [600, 880, 1]], B, { R: 30, dome: .6, w: 13, cast: 12, lift: .02, ...S }, () => { const e = [[530, 826], [484, 886], [470, 938], [476, 958]].map(([x, y]) => [x + 12, y]); line(e, 12, LIT); cut([[528, 870], [512, 912], [514, 950]], 12, EDGE); });
}
// Three rings between the first plate and the skull. The rig shares out among them what the head does.
const MAW = ['#170e0c', '#431a15'];
const NECK = [[474, 938, 60], [444, 950, 60], [414, 960, 58]], JT = [500, 936], HN = [206, 1034], HF = [160, 984];
function neck() { NECK.forEach(([x, y, r], i) => { layer('neck' + i); part(Array.from({ length: 14 }, (_, j) => { const a = j * PI / 7; return [x + cos(a) * r * .6 + sin(a) * 9, y + sin(a) * r * 1.1]; }), ['#26211e', '#453e37', '#7a7065', '#8f8578', '#ab9f8d'], { R: 34, dome: .9, w: 12, cast: 12, up: .12 }, () => cut([[x - 20, y - 4], [x - 22, y + 24], [x - 12, y + 50]], 10, '#a1968a')); }); }
const SOCKET = [[204, 984, 1], [236, 950], [296, 924], [366, 920], [416, 946, 1], [388, 988], [330, 1012], [256, 1010]];
function head() {
    const DK = ['#151210', '#211d1a', '#332d28', '#423b35', '#564d45'];
    // mandibles: short, heavy, notched inside; they part sideways, the far one up and the near one down
    layer('mand_far'); part([[176, 952, 1], [120, 946], [66, 958], [30, 988], [14, 1038, 1], [44, 1016], [62, 1026, 1], [70, 1004], [92, 1016, 1], [102, 996], [128, 1008, 1], [176, 1018, 1]], DK, { R: 22, dome: .7, w: 12, cast: 0, ...S }, () => cut([[140, 964], [84, 970], [44, 1000]], 10, DK[4]));
    // an opening and not a thing: nearly black, no line of its own, dark red only far back in the throat
    layer('maw'); fill([[250, 966, 1], [170, 962], [128, 980], [140, 1004], [134, 1030], [170, 1056], [250, 1060, 1]], MAW[0]); fill([[250, 992, 1], [196, 988], [166, 1000], [160, 1014], [172, 1030], [206, 1040], [250, 1040, 1]], MAW[1]); fill([[250, 1000, 1], [204, 998], [182, 1008], [184, 1020], [208, 1030], [250, 1032, 1]], MAW[0]);
    layer('palp'); N.feeler([[240, 1054, 13], [214, 1090, 12], [170, 1106, 8]], 3, ['#2a2521', '#4a443d', '#8f8578', '#ab9f8d', '#c0b5a3'], 8);
    layer('mand'); part([[246, 1000, 1], [200, 994], [160, 1006, 1], [146, 1030], [122, 1018, 1], [110, 1042], [84, 1028, 1], [72, 1046], [48, 1030], [26, 992, 1], [20, 1036], [48, 1078], [104, 1098], [176, 1092], [250, 1066, 1]], LOWT, { R: 26, dome: .8, w: 12, cast: 10, up: .08, ...S }, () => { cut([[216, 1036], [150, 1060], [74, 1062]], 15, LIT); cut([[196, 1066], [140, 1080], [92, 1078]], 8, LOWT[3]); });
    layer('skull'); part([[420, 900, 1], [300, 880], [180, 900], [118, 940], [104, 968], [122, 1000], [176, 1016], [236, 1046], [310, 1066], [372, 1050], [408, 1000], [420, 940]], LOWT, { R: 40, dome: .6, w: 13, cast: 14, ...S }, () => { cut([[124, 970], [156, 984], [196, 992]], 11, LOWT[4]); });
    layer('socket'); part(SOCKET, [DARK, DARK, '#2a2421', '#2a2421', '#3a332e'], { R: 16, dome: -.6, w: 12, cast: 0, ...S });
    layer('eyeball'); part([[200, 984], [250, 934], [340, 908], [430, 930], [420, 990], [330, 1020], [240, 1020]], T.eye, { R: 60, dome: .7, w: 0, cast: 0, ...S }, () => { fill([[190, 1030, 1], [260, 1002], [350, 992], [440, 960, 1], [440, 1040, 1]], '#a8702e'); });
    for (const [n, x, y] of [[0, 276, 972], [1, 344, 962]]) { layer('slit' + n); fill([[x + 7, y - 42, 1], [x + 14, y], [x - 5, y + 44, 1], [x - 12, y + 2]], ink); }
    layer('glint'); fill([[252, 962], [262, 950], [272, 950], [262, 964]], P.porcelain);
    // thick lids: the upper one comes down over the eye, the lower one meets it
    layer('lid'); part([[170, 860, 1], [450, 820, 1], [446, 936], [380, 934], [306, 944], [240, 972], [188, 1000, 1]], LOWT, { R: 18, dome: .2, w: 11, cast: 0, up: .12, ...S }, () => { line([[446, 936], [380, 934], [306, 944], [240, 972], [188, 1000]].map(([x, y]) => [x, y - 11]), 9, LOWT[4]); });
    layer('lowlid'); part([[190, 1060, 1], [196, 992], [250, 1000], [330, 1002], [392, 980], [430, 940], [460, 1060, 1]], LOWT, { R: 16, dome: .2, w: 11, cast: 0, up: .04, ...S }, () => cut([[250, 1012], [320, 1014], [380, 996]], 7, LOWT[4]));
    layer('cheek'); part([[192, 1000, 1], [236, 1010], [300, 1004], [352, 982], [388, 940], [416, 930, 1], [422, 980], [400, 1036], [348, 1070], [286, 1070], [226, 1044]], B, { R: 36, dome: .9, w: 13, cast: 14, lift: -.02, ...S }, () => { cut([[374, 984], [346, 1014], [290, 1030]], 14, LIT); cut([[398, 992], [378, 1028], [338, 1048]], 8, EDGE); });
    // feelers: short, jointed, out of rings on the brow
    layer('feel_far'); N.feeler([[196, 866, 13], [168, 820, 11], [120, 800, 9], [68, 812, 6]], 5, DK, 9); part(N.ring(198, 870, 20, 13, 10, 0, -.5), DK, { w: 9, cast: 0 });
    layer('feel'); N.feeler([[176, 924, 15], [144, 876, 14], [88, 856, 12], [22, 876, 7]], 5, ['#2a2521', '#4a443d', '#7a7065', '#8f8578', '#ab9f8d'], 9);
    layer('feel_ring'); part(N.ring(176, 926, 27, 18, 12, 0, -.45), B, { R: 9, w: 10, cast: 0, up: .12 }); fill(N.ring(175, 924, 15, 9, 10, 0, -.45), ink);
}
const BALL = [960, 330];
const o = (a, r, k) => { const q = [BALL[0] + cos(a) * r, BALL[1] + sin(a) * r]; if (k) q.push(1); return q; };
// The last segment and the claw that holds the ball from above.
const CLAW = o(-1.40, 306);
function tailEnd() {
    layer('claw'); { const c = [[-1.22, 306, 52], [-1.44, 306, 50], [-1.66, 292, 41], [-1.90, 268, 29], [-2.10, 244, 16], [-2.26, 224, 2]].map(([a, r, w]) => [...o(a, r), w]), t = tube(c); part(hull(t, 0, 1, 1, -1, 16, true), T.tooth, { R: 34, dome: .6, w: 12, cast: 14, up: .04, ...S }, () => {
        fill([t.pt(-.02, 2, 1), t.pt(.26, 1.4, 1), t.pt(.33, .3), t.pt(.27, -.3), t.pt(.36, -1.5, 1), t.pt(0, -2, 1)], B[1]); fill([t.pt(-.02, 2, 1), t.pt(.18, 1.4, 1), t.pt(.25, .3), t.pt(.19, -.3), t.pt(.27, -1.5, 1), t.pt(0, -2, 1)], B[2]); cut([t.pt(.36, -.35), t.pt(.58, -.4), t.pt(.84, -.3)], 15, P.porcelain); cut([t.pt(.4, .5), t.pt(.62, .5), t.pt(.86, .4)], 10, P.shell_sand); }); }
    layer('seg1'); part([o(-.86, 262, 1), o(-1.12, 258), o(-1.36, 250, 1), o(-1.43, 300), o(-1.38, 374, 1), o(-1.16, 404), o(-.86, 420, 1)], B, { R: 50, dome: .7, w: 13, cast: 18, rim: B[4], ...S }, () => { cut([o(-1.08, 356), o(-1.2, 350), o(-1.3, 338)], 16, LIT); N.lip([o(-1.34, 236), o(-1.43, 300), o(-1.37, 390)], 9, B[4]); });
}
module.exports = { MAW, TIP: o(-2.26, 224), FARW, NEARW, collar, neck, head, tailEnd, NECK, JT, HN, HF, SOCKET, CLAW };
