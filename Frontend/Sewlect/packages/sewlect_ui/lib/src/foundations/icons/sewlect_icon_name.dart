enum SewlectIconName {
  home('home', hasFilled: true),
  spark('spark'),
  bookmark('bookmark', hasFilled: true),
  user('user', hasFilled: true),
  heart('heart', hasFilled: true),
  share('share'),
  hanger('hanger'),
  filter('filter'),
  tune('tune'),
  back('back'),
  cam('cam'),
  chev('chev'),
  history('history'),
  lock('lock'),
  more('more'),
  plus('plus'),
  send('send'),
  check('check'),
  eye('eye'),
  eyeOff('eye_off'),
  trash('trash'),
  search('search'),
  close('close'),
  logOut('log_out'),
  top('role_top'),
  bottom('role_bottom'),
  fullBody('role_full_body'),
  footwear('role_footwear'),
  outerwear('role_outerwear'),
  accessory('role_accessory');

  new(this.fileName, {this.hasFilled = false});

  final String fileName;
  final bool hasFilled;
}
