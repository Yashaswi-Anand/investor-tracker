import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/domain/usecases/registrar_portal.dart';

Ipo _ipo({String? registrar, String? url}) => Ipo(
  slug: 'x',
  name: 'X Limited',
  status: IpoStatus.allotment,
  registrar: registrar,
  registrarUrl: url,
);

void main() {
  test('the link host picks the registrar', () {
    expect(
      registrarAllotmentPage(_ipo(url: 'https://www.linkintime.co.in/')),
      Uri.parse('https://in.mpms.mufg.com/Initial_Offer/public-issues.html'),
    );
  });

  test('the name is used when there is no link', () {
    expect(
      registrarAllotmentPage(_ipo(registrar: 'Bigshare Services Pvt Ltd')),
      Uri.parse('https://ipo.bigshareonline.com/IPO_Status.html'),
    );
    expect(
      registrarAllotmentPage(_ipo(registrar: 'Kfintech Technologies Ltd.')),
      Uri.parse('https://ipostatus.kfintech.com/'),
    );
  });

  test('an unknown registrar keeps its own link, or has none', () {
    expect(
      registrarAllotmentPage(
        _ipo(registrar: 'New RTA', url: 'https://newrta.in/status'),
      ),
      Uri.parse('https://newrta.in/status'),
    );
    expect(registrarAllotmentPage(_ipo(registrar: 'New RTA')), isNull);
    expect(registrarAllotmentPage(_ipo(url: 'javascript:alert(1)')), isNull);
  });
}
