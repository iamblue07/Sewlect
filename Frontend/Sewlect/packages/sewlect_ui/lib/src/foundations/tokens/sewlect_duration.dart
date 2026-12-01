enum SewlectDuration {
  short(Duration(milliseconds: 150)),
  medium(Duration(milliseconds: 250)),
  long(Duration(milliseconds: 400)),
  stitchRun(Duration(milliseconds: 700)),
  pulse(Duration(milliseconds: 1200));

  new(this.value);

  final Duration value;
}
