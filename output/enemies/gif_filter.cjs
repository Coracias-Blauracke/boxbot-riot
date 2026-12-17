// The ffmpeg filter every enemy GIF is encoded with, kept in one place so all
// generators make them the same way.
//
// A GIF holds 256 colours. One palette for the whole clip and no dithering
// suit flat art, but they broke soft glows into visible rings - the
// Burstback's detonation and the Spinecaster's red flash. Each frame now gets
// its own palette (stats_mode=single, new=1) and error-diffusion dithering,
// which turns the rings into a fine grain. Every frame is opaque, so no slot
// is reserved for transparency.
//
// Only the preview GIFs use this. The sheets in art/ are PNGs and are written
// before it runs.
module.exports='split[a][b];[a]palettegen=stats_mode=single:reserve_transparent=0[p];'+
 '[b][p]paletteuse=new=1:dither=sierra2_4a';
