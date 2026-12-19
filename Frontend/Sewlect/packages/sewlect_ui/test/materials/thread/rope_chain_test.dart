import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect_ui/src/materials/thread/rope_chain.dart';

void main() {
  const pin = Offset(300, -16);
  const eyelet = Offset(260, 300);
  const half = 6;

  RopeChain rope() => RopeChain()
    ..configure(
      pin: pin,
      eyelet: eyelet,
      fromControl: const Offset(0, 20),
      toControl: const Offset(10, -20),
      waveSpeed: 40,
      damping: 3.5,
    );

  test('it rests exactly on its curve, pin to eyelet', () {
    final chain = rope();

    expect(chain.atRest, isTrue);
    expect(chain.bead(0), pin);
    expect(chain.bead(chain.segments), eyelet);
    final bounds = chain.path().getBounds();
    expect(bounds.top, closeTo(pin.dy, 0.01));
    expect(bounds.bottom, closeTo(eyelet.dy, 12));
  });

  test('the middle trails an eyelet that is moved at once', () {
    final chain = rope();
    final rest = chain.bead(half);

    chain.advance(1 / 60, const Offset(-20, 0));

    expect(chain.atRest, isFalse);
    expect(chain.bead(chain.segments).dx, eyelet.dx - 20);
    // The end has moved all of 20 and the middle has hardly started.
    expect((chain.bead(half) - rest).distance, lessThan(2));
  });

  test('it bows past its steady shape, settles, and rests again', () {
    final chain = rope();
    final rest = chain.bead(half);

    var furthest = 0.0;
    for (var frame = 0; frame < 90; frame++) {
      chain.advance(1 / 60, const Offset(-20, 0));
      furthest = furthest > rest.dx - chain.bead(half).dx
          ? furthest
          : rest.dx - chain.bead(half).dx;
    }
    for (var frame = 0; frame < 300; frame++) {
      chain.advance(1 / 60, const Offset(-20, 0));
    }
    // Held away, the thread settles to a steady shape between the ends, about
    // halfway at its middle, and it swung past that on the way.
    expect(chain.steady, isTrue);
    expect(rest.dx - chain.bead(half).dx, closeTo(10, 1.5));
    expect(furthest, greaterThan(rest.dx - chain.bead(half).dx + 1));

    var frames = 0;
    while (chain.advance(1 / 60, Offset.zero) && frames++ < 900) {}
    expect(chain.atRest, isTrue);
    expect(chain.bead(half), rest);
  });

  test('it stays stable on a long frame', () {
    final chain = rope();

    for (var frame = 0; frame < 120; frame++) {
      chain.advance(0.5, Offset(frame.isEven ? 30 : -30, 0));
    }

    final bounds = chain.path().getBounds();
    expect(bounds.width.isFinite, isTrue);
    expect(bounds.width, lessThan(400));
  });
}
