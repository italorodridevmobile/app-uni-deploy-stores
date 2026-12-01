import 'package:app_colabora_unimedjp/app/data/models/collaborator/food_donation.model.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/food_donations/controller/donate.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/food_donations/enums/food_donation_status.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/food_donations/view/components/food_donation_format.dart';
import 'package:flutter_test/flutter_test.dart';

FoodVariantModel _variant(int id) => FoodVariantModel.fromJson({
  'id': id,
  'name': 'Arroz $id kg',
  'brand': 'Marca',
  'quantityPerPackage': 5,
  'itemUnitLabel': 'kg',
});

void main() {
  group('models', () {
    test(
      'campaign reads progress and requirements with decimal quantities',
      () {
        final campaign = FoodCampaignModel.fromJson({
          'id': 1,
          'name': 'Natal Solidario',
          'openForDonations': true,
          'needBonusPercent': 20,
          'progress': {
            'targetBaskets': 10,
            'completeBasketsPossible': 3,
            'overallProgressPercent': 42.5,
          },
          'requirements': [
            {
              'id': 7,
              'foodItemName': 'Arroz',
              'unitLabel': 'kg',
              'requiredQuantity': 50,
              'receivedQuantity': 12.5,
              'remainingQuantity': 37.5,
              'needStatus': 'NEEDED',
              'stillNeeded': true,
            },
          ],
        });

        expect(campaign.openForDonations, isTrue);
        expect(campaign.progress!.overallProgressPercent, 42.5);
        expect(campaign.requirements.single.receivedQuantity, 12.5);
        expect(campaign.requirements.single.stillNeeded, isTrue);
      },
    );

    test('donation reads items and pending flag', () {
      final donation = DonationModel.fromJson({
        'id': 3,
        'status': 'PENDING',
        'pointsAwarded': 0,
        'estimatedPoints': 40,
        'items': [
          {'id': 1, 'declaredPackages': 2, 'declaredQuantity': 10},
        ],
      });

      expect(donation.isPending, isTrue);
      expect(donation.items.single.declaredPackages, 2);
      expect(donation.items.single.acceptedPackages, isNull);
    });

    test('barcode lookup without variant is not usable', () {
      final lookup = BarcodeLookupModel.fromJson({'partOfCampaign': false});
      expect(lookup.variant, isNull);
      expect(lookup.partOfCampaign, isFalse);
    });
  });

  group('DonateController cart', () {
    late DonateController controller;

    setUp(() => controller = DonateController());

    test('adding the same product again increments its packages', () {
      controller.addVariant(_variant(1), estimatedPointsPerPackage: 10);
      controller.addVariant(_variant(1), estimatedPointsPerPackage: 10);

      expect(controller.cart.single.packages, 2);
      expect(controller.estimatedPoints, 20);
    });

    test('decreasing below one package removes the product', () {
      controller.addVariant(_variant(1));
      controller.changePackages(controller.cart.single, 0);

      expect(controller.cart, isEmpty);
    });

    test('packages are capped at the backend limit', () {
      controller.addVariant(_variant(1));
      controller.changePackages(controller.cart.single, 5000);

      expect(controller.cart.single.packages, DonateController.maxPackages);
    });

    test('rejects more distinct products than the backend accepts', () {
      for (var i = 1; i <= DonateController.maxItems; i++) {
        expect(controller.addVariant(_variant(i)), isNull);
      }

      expect(controller.addVariant(_variant(999)), isNotNull);
      expect(controller.cart.length, DonateController.maxItems);
    });
  });

  group('labels', () {
    test('backend statuses are shown in Portuguese', () {
      expect(
        FoodDonationStatusEnum.donation('PENDING').$1,
        'Aguardando entrega',
      );
      expect(FoodDonationStatusEnum.item('ACCEPTED').$1, 'Aceito');
      expect(FoodDonationStatusEnum.need('NEEDED').$1, 'Precisando');
      expect(FoodDonationStatusEnum.donation('UNKNOWN').$1, isEmpty);
    });

    test('dates and quantities use Brazilian format', () {
      expect(FoodDonationFormat.date('2026-12-24'), '24/12/2026');
      expect(FoodDonationFormat.date('2026-12-24T10:30:00'), '24/12/2026');
      expect(FoodDonationFormat.quantity(1.5, 'kg'), '1,5 kg');
      expect(FoodDonationFormat.date(null), '');
    });
  });
}
