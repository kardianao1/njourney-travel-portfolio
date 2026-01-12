import 'package:get/get.dart';
import 'package:onjourney_mobile/features/home/domain/entities/destination.dart';
import 'package:onjourney_mobile/features/home/domain/entities/navigation_item.dart';
import 'package:onjourney_mobile/features/home/domain/entities/promo.dart';
import 'package:onjourney_mobile/features/home/domain/repositories/destination_repository.dart';
import 'package:onjourney_mobile/features/home/data/repositories/destination_repository_impl.dart';

class HomeController extends GetxController {
  final RxList<Destination> _popularDestinations = <Destination>[].obs;
  final RxList<NavigationItem> _navigationItems = <NavigationItem>[].obs;
  final RxList<Promo> _ongoingPromos = <Promo>[].obs;
  final RxBool _isLoading = false.obs;
  final RxInt _selectedBottomNavIndex = 0.obs;
  final RxString _errorMessage = ''.obs;
  
  late final DestinationRepository _destinationRepository;
  
  List<Destination> get popularDestinations => _popularDestinations;
  List<NavigationItem> get navigationItems => _navigationItems;
  List<Promo> get ongoingPromos => _ongoingPromos;
  bool get isLoading => _isLoading.value;
  int get selectedBottomNavIndex => _selectedBottomNavIndex.value;
  String get errorMessage => _errorMessage.value;
  
  @override
  void onInit() {
    super.onInit();
    _destinationRepository = DestinationRepositoryImpl();
    _initializeData();
  }

  void _initializeData() {
    _loadNavigationItems();
    _loadPopularDestinations();
    _loadOngoingPromos();
  }

  Future<void> refreshData() async {
    await _loadPopularDestinations();
  }
  
  void _loadNavigationItems() {
    _navigationItems.value = [
      const NavigationItem(
        id: '1',
        title: 'Plan',
        icon: 'calendar_today',
        route: '/plan',
      ),
      const NavigationItem(
        id: '2',
        title: 'Agent',
        icon: 'luggage',
        route: '/agent',
      ),
      const NavigationItem(
        id: '3',
        title: 'Explore',
        icon: 'explore',
        route: '/explore',
      ),
      const NavigationItem(
        id: '4',
        title: 'Transport',
        icon: 'directions_car',
        route: '/transport',
      ),
      const NavigationItem(
        id: '5',
        title: 'Rent',
        icon: 'scooter',
        route: '/rent',
      ),
    ];
  }
  
  Future<void> _loadPopularDestinations() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      update();
      
      final destinations = await _destinationRepository.getPopularDestinations();
      _popularDestinations.value = destinations;
    } catch (e) {
      _errorMessage.value = e.toString();
      _loadFallbackDestinations();
    } finally {
      _isLoading.value = false;
      update();
    }
  }

  void _loadFallbackDestinations() {
    _popularDestinations.value = [
      const Destination(
        id: '1',
        name: 'Kebun Raya Bedugul',
        location: 'Bali, Indonesia',
        imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=400',
        rating: 4.8,
        reviewCount: 1250,
      ),
      const Destination(
        id: '2',
        name: 'Jatiluwih',
        location: 'Bali, Indonesia',
        imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400',
        rating: 4.9,
        reviewCount: 980,
      ),
      const Destination(
        id: '3',
        name: 'Tanah Lot',
        location: 'Bali, Indonesia',
        imageUrl: 'https://images.unsplash.com/photo-1537953773345-d172ccf13cf1?w=400',
        rating: 4.7,
        reviewCount: 2100,
      ),
    ];
  }
  
  void _loadOngoingPromos() {
    _ongoingPromos.value = [
      Promo(
        id: '1',
        title: 'Summer Getaway',
        description: 'Book your dream vacation now',
        imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
        discount: '30% OFF',
        expiryDate: DateTime.now().add(const Duration(days: 30)),
      ),
    ];
  }
  
  void onDestinationTap(Destination destination) {
    Get.snackbar('Destination', 'Selected: ${destination.name}');
  }
  
  void onNavigationItemTap(NavigationItem item) {
    Get.snackbar('Navigation', 'Selected: ${item.title}');
  }
  
  void onPromoTap(Promo promo) {
    Get.snackbar('Promo', 'Selected: ${promo.title}');
  }
  
  void onSearchTap() {
    Get.snackbar('Search', 'Search functionality coming soon!');
  }
  
  void onNotificationTap() {
    Get.snackbar('Notifications', 'You have 99+ notifications');
  }
  
  void onBottomNavTap(int index) {
    _selectedBottomNavIndex.value = index;
    update();
  }
}
