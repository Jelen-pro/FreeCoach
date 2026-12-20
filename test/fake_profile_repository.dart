import 'package:freecoach/features/nutrition/domain/nutrition_calculator.dart';
import 'package:freecoach/features/onboarding/domain/profile_repository.dart';
import 'package:freecoach/features/onboarding/domain/user_profile.dart';

UserProfile sampleProfile() => const UserProfile(
  fullName: 'Asha Rao',
  birthYear: 1996,
  sex: Sex.female,
  heightCm: 160,
  weightKg: 60,
  targetWeightKg: 55,
  goal: FitnessGoal.weightLoss,
  activity: ActivityLevel.light,
  underCare: false,
  vegetarian: true,
  eatsEggs: false,
  eatsDairy: true,
  eatsChicken: false,
  eatsFish: false,
  eatsRedMeat: false,
  allergies: [],
  dislikedFoods: [],
  budget: Budget.low,
);

class FakeProfileRepository extends ProfileRepository {
  FakeProfileRepository({UserProfile? profile}) {
    _profile = profile;
  }

  ProfileStatus _status = ProfileStatus.idle;
  UserProfile? _profile;
  final saved = <UserProfile>[];

  @override
  ProfileStatus get status => _status;
  @override
  UserProfile? get profile => _profile;
  @override
  String? get error => null;

  @override
  Future<void> load() async {
    _status = ProfileStatus.ready;
    notifyListeners();
  }

  @override
  Future<void> save(UserProfile p) async {
    _profile = p;
    saved.add(p);
    notifyListeners();
  }

  @override
  void clear() {
    _status = ProfileStatus.idle;
    _profile = null;
    notifyListeners();
  }
}
