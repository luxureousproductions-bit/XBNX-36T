// Artwork choice, the same rules as XboxOSv2 (utils.js and
// Global/BoxArtGridItem.qml), so both themes read Pegasus X's art alike.
// Pegasus X puts ES-DE covers and 3D boxes both in boxFront (it lists the
// 3D ones in extra.box3d) and miximages in steam.

function urlKey(url) {
  let s = String(url || "");
  if (s.indexOf("file://") === 0) s = s.substring(7);
  try { s = decodeURIComponent(s); } catch (e) {}
  return s;
}

// Pegasus X lists the game's 3D boxes in extra.box3d; the file name is
// the fallback for stock Pegasus.
export function is3dFor(game, path) {
  if (!path) return false;
  let list = (game && game.extra) ? game.extra.box3d : null;
  if (list) {
    if (typeof list === "string") list = [list];
    const key = urlKey(path);
    for (let i = 0; i < list.length; i++) if (urlKey(list[i]) === key) return true;
  }
  const p = String(path).toLowerCase();
  return p.includes("box3d") || p.includes("box_3d") || p.includes("3dbox");
}

export function isSteamHeader(game) {
  return !!(game && game.assets.boxFront && game.assets.boxFront.includes("/header.jpg"));
}

function steamAppPath(game) {
  return game.assets.boxFront.split("header")[0];
}

function miximage(game) {
  const steamList = game.assets.steamList || [];
  for (let i = 0; i < steamList.length; i++) {
    const p = steamList[i].toLowerCase();
    if (p.includes("miximage") || p.includes("mix_image")) return steamList[i];
  }
  if (game.assets.steam) return game.assets.steam;
  const boxList = game.assets.boxFrontList || [];
  for (let j = 0; j < boxList.length; j++) {
    const p = boxList[j].toLowerCase();
    if (p.includes("miximage") || p.includes("mix_image")) return boxList[j];
  }
  return "";
}

// A real 2D box front only (no 3D box, no fallback art): "" if none.
export function boxFront2d(game) {
  if (!game) return "";
  if (isSteamHeader(game)) return steamAppPath(game) + "/library_600x900_2x.jpg";
  const list = game.assets.boxFrontList || [];
  for (let i = 0; i < list.length; i++) {
    if (!is3dFor(game, list[i])) return list[i];
  }
  return "";
}

// XboxOSv2's "Box Art" (2D) choice: the first box front that isn't a 3D
// box, then the same fallbacks.
export function boxArt(game) {
  if (!game) return "";
  return boxFront2d(game)
    || game.assets.boxFront
    || game.assets.boxBack
    || game.assets.poster
    || game.assets.banner
    || game.assets.tile
    || game.assets.cartridge
    || miximage(game)
    || game.assets.logo
    || "";
}

export function logo(game) {
  if (!game) return "";
  if (isSteamHeader(game)) return steamAppPath(game) + "/logo.png";
  return game.assets.logo || "";
}

export function fanArt(game) {
  if (!game) return "";
  if (isSteamHeader(game)) return steamAppPath(game) + "/library_hero.jpg";
  return game.assets.background || (game.assets.screenshotList || [])[0] || "";
}
