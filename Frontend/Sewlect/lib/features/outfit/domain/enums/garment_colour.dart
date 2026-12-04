enum GarmentColour {
  black({'black'}),
  white({'white'}),
  grey({'grey', 'gray'}),
  charcoal({'charcoal', 'gunmetal'}),
  navy({'navy'}),
  blue({'blue', 'cobalt', 'indigo'}),
  teal({'teal', 'turquoise'}),
  denim({'denim'}),
  beige({'beige', 'nude', 'taupe'}),
  cream({'cream', 'ivory'}),
  tan({'tan', 'camel', 'caramel'}),
  brown({'brown'}),
  khaki({'khaki'}),
  olive({'olive'}),
  green({'green', 'sage', 'mint', 'emerald'}),
  red({'red', 'crimson'}),
  burgundy({'burgundy', 'maroon', 'wine', 'mulberry'}),
  orange({'orange', 'coral', 'peach', 'apricot', 'amber'}),
  rust({'rust', 'terracotta', 'copper'}),
  yellow({'yellow', 'lemon'}),
  mustard({'mustard'}),
  purple({'purple', 'lavender', 'violet', 'plum', 'mauve'}),
  pink({'pink', 'rose', 'blush', 'fuchsia', 'magenta', 'berry', 'raspberry'}),
  gold({'gold', 'bronze'}),
  silver({'silver'});

  new(this.keywords);

  final Set<String> keywords;

  static final _separator = RegExp(r'[\s-]+');

  static GarmentColour? of(String name) {
    for (final token in name.toLowerCase().split(_separator)) {
      for (final colour in values) {
        if (colour.keywords.contains(token)) {
          return colour;
        }
      }
    }
    return null;
  }
}
