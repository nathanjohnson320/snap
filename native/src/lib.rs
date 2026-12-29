use resvg::tiny_skia::{Pixmap, Transform};
use resvg::usvg::{fontdb::Database, FontdbResolver, Options, Resolvers, Tree};
use rustler::{Binary, Env, OwnedBinary};

const FONT: &[u8] = include_bytes!("../../fonts/JetBrainsMono-Regular.ttf");
const SCALE: f32 = 2.0;

#[rustler::nif(schedule = "DirtyCpu")]
fn svg_to_png<'a>(env: Env<'a>, svg: String) -> Result<Binary<'a>, String> {
    let png = rasterize(&svg)?;
    encode_png(env, &png)
}

fn rasterize(svg: &str) -> Result<Vec<u8>, String> {
    let mut opt = Options::default();
    opt.font_family = "JetBrains Mono".to_string();
    opt.font_size = 14.0;

    let resolver = FontdbResolver::new(|| {
        let mut db = Database::new();
        db.load_font_data(FONT.to_vec());
        db.set_monospace_family("JetBrains Mono");
        db.set_sans_serif_family("JetBrains Mono");
        db
    });
    let resolvers = Resolvers {
        font: &resolver,
        ..Resolvers::default()
    };

    let tree = Tree::from_str(svg, &opt, &resolvers).map_err(|err| err.to_string())?;
    let size = tree.size();
    let width = ((size.width() * SCALE).ceil() as u32).max(1);
    let height = ((size.height() * SCALE).ceil() as u32).max(1);
    let mut pixmap = Pixmap::new(width, height).ok_or_else(|| "could not allocate pixmap".to_string())?;
    resvg::render(&tree, Transform::from_scale(SCALE, SCALE), &mut pixmap.as_mut());
    pixmap.encode_png().map_err(|err| err.to_string())
}

fn encode_png<'a>(env: Env<'a>, png: &[u8]) -> Result<Binary<'a>, String> {
    let mut binary = OwnedBinary::new(png.len());
    binary.as_mut_slice().copy_from_slice(png);
    Ok(Binary::from_owned(binary, env))
}

rustler::init!("codesnap_raster");

