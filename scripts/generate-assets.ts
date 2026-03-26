import sharp from "sharp";
import * as fs from "fs";
import * as path from "path";

const A = path.resolve(__dirname, "..", "apps");
const SZ = [{l:"iPhone67",w:1290,h:2796},{l:"iPhone65",w:1284,h:2778},{l:"iPhone55",w:1242,h:2208}];
function e(s:string){return s.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");}
