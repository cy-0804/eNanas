import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:enanas/services/user_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final UserService _userService = UserService();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  File? _imageFile;
  String? _currentImageUrl;

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _postcodeController = TextEditingController();
  final _shopNameController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _shopPostcodeController = TextEditingController();
  final _instagramController = TextEditingController();
  final _facebookController = TextEditingController();
  final _tiktokController = TextEditingController();

  String? _selectedState;
  String? _selectedCity;
  String? _selectedShopState;
  String? _selectedShopCity;

  // Malaysia States and Cities Data
  final Map<String, List<String>> _malaysiaPlaces = {
    'Johor': [
      'Johor Bahru',
      'Tebrau',
      'Pasir Gudang',
      'Bukit Indah',
      'Skudai',
      'Kluang',
      'Batu Pahat',
      'Muar',
      'Ulu Tiram',
      'Senai',
      'Segamat',
      'Kulai',
      'Kota Tinggi',
      'Pontian Kechil',
      'Tangkak',
      'Bukit Bakri',
      'Yong Peng',
      'Pekan Nenas',
      'Labis',
      'Mersing',
      'Simpang Renggam',
      'Parit Raja',
      'Kelapa Sawit',
      'Buloh Kasap',
      'Chaah',
    ],
    'Kedah': [
      'Sungai Petani',
      'Alor Setar',
      'Kulim',
      'Jitra',
      'Baling',
      'Pendang',
      'Langkawi',
      'Yan',
      'Sik',
      'Kuala Nerang',
      'Pokok Sena',
      'Bandar Baharu',
    ],
    'Kelantan': [
      'Kota Bharu',
      'Pangkal Kalong',
      'Tanah Merah',
      'Peringat',
      'Wakaf Bharu',
      'Kadok',
      'Pasir Mas',
      'Gua Musang',
      'Kuala Krai',
      'Tumpat',
    ],
    'Melaka': [
      'Melaka City',
      'Batu Berendam',
      'Ayer Keroh',
      'Klebang',
      'Masjid Tanah',
      'Sungai Udang',
      'Bukit Rambai',
      'Alor Gajah',
      'Jasin',
    ],
    'Negeri Sembilan': [
      'Seremban',
      'Port Dickson',
      'Nilai',
      'Bahau',
      'Tampin',
      'Kuala Pilah',
    ],
    'Pahang': [
      'Kuantan',
      'Temerloh',
      'Bentong',
      'Mentakab',
      'Raub',
      'Jerantut',
      'Pekan',
      'Kuala Lipis',
      'Bandar Jengka',
      'Bukit Tinggi',
    ],
    'Penang': [
      'George Town',
      'Bukit Mertajam',
      'Sungai Ara',
      'Gelugor',
      'Ayer Itam',
      'Butterworth',
      'Perai',
      'Nibong Tebal',
      'Permatang Pauh',
      'Tanjung Tokong',
      'Kepala Batas',
      'Tanjung Bungah',
      'Juru',
    ],
    'Perak': [
      'Ipoh',
      'Taiping',
      'Sitiawan',
      'Simpang Empat',
      'Teluk Intan',
      'Batu Gajah',
      'Lumut',
      'Kampung Koh',
      'Kuala Kangsar',
      'Sungai Siput Utara',
      'Tapah',
      'Bidor',
      'Parit Buntar',
      'Ayer Tawar',
      'Bagan Serai',
      'Tanjung Malim',
      'Pantai Remis',
      'Kampar',
    ],
    'Perlis': ['Kangar', 'Kuala Perlis'],
    'Sabah': [
      'Kota Kinabalu',
      'Sandakan',
      'Tawau',
      'Lahad Datu',
      'Keningau',
      'Putatan',
      'Donggongon',
      'Semporna',
      'Kudat',
      'Kunak',
      'Papar',
      'Ranau',
      'Beaufort',
      'Kinarut',
      'Kota Belud',
    ],
    'Sarawak': [
      'Kuching',
      'Miri',
      'Sibu',
      'Bintulu',
      'Limbang',
      'Sarikei',
      'Sri Aman',
      'Kapit',
      'Batu 8',
      'Kota Samarahan',
    ],
    'Selangor': [
      'Subang Jaya',
      'Klang',
      'Ampang Jaya',
      'Shah Alam',
      'Petaling Jaya',
      'Cheras',
      'Kajang',
      'Selayang Baru',
      'Rawang',
      'Taman Greenwood',
      'Semenyih',
      'Banting',
      'Balakong',
      'Gombak Setia',
      'Kuala Selangor',
      'Serendah',
      'Bukit Beruntung',
      'Pengkalan Kundang',
      'Jenjarom',
      'Sungai Besar',
      'Batu Arang',
      'Tanjung Sepat',
      'Kuang',
      'Kuala Kubu Baharu',
      'Batang Berjuntai',
      'Bandar Baru Salak Tinggi',
      'Sekinchan',
      'Sabak',
      'Tanjung Karang',
      'Beranang',
      'Sungai Pelek',
    ],
    'Terengganu': [
      'Kuala Terengganu',
      'Chukai',
      'Dungun',
      'Kerteh',
      'Kuala Berang',
      'Marang',
      'Paka',
      'Jerteh',
    ],
    'Kuala Lumpur': ['Kuala Lumpur'],
    'Labuan': ['Labuan'],
    'Putrajaya': ['Putrajaya'],
  };

  List<String> get _states => _malaysiaPlaces.keys.toList()..sort();

  List<String> _getCitiesForState(String? state) {
    if (state == null || !_malaysiaPlaces.containsKey(state)) {
      return [];
    }
    return _malaysiaPlaces[state]!..sort();
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final data = await _userService.getUserProfile(user.uid);
        if (data != null && mounted) {
          setState(() {
            _firstNameController.text = data['firstName'] ?? '';
            _lastNameController.text = data['lastName'] ?? '';
            _idNumberController.text = data['idNumber'] ?? '';
            _contactNumberController.text = data['contactNumber'] ?? '';
            _addressController.text = data['address'] ?? '';
            _postcodeController.text = data['postcode'] ?? '';
            _shopNameController.text = data['shopName'] ?? '';
            _shopAddressController.text = data['shopAddress'] ?? '';
            _shopPostcodeController.text = data['shopPostcode'] ?? '';
            _instagramController.text = data['instagram'] ?? '';
            _facebookController.text = data['facebook'] ?? '';
            _tiktokController.text = data['tiktok'] ?? '';

            _selectedState = data['state'];
            // Validate if the loaded city belongs to the state, otherwise reset
            if (_selectedState != null &&
                _malaysiaPlaces.containsKey(_selectedState)) {
              final cities = _malaysiaPlaces[_selectedState]!;
              if (cities.contains(data['city'])) {
                _selectedCity = data['city'];
              } else {
                _selectedCity = null;
              }
            } else {
              _selectedCity = null;
            }

            _selectedShopState = data['shopState'];
            // Validate shop city
            if (_selectedShopState != null &&
                _malaysiaPlaces.containsKey(_selectedShopState)) {
              final cities = _malaysiaPlaces[_selectedShopState]!;
              if (cities.contains(data['shopCity'])) {
                _selectedShopCity = data['shopCity'];
              } else {
                _selectedShopCity = null;
              }
            } else {
              _selectedShopCity = null;
            }

            _currentImageUrl = data['profileImage'];
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage(String userId) async {
    if (_imageFile == null) return _currentImageUrl;

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('$userId.jpg');

      await storageRef.putFile(_imageFile!);
      return await storageRef.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not logged in');

      final imageUrl = await _uploadImage(user.uid);

      final data = {
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'displayName':
            '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}',
        'idNumber': _idNumberController.text.trim(),
        'contactNumber': _contactNumberController.text.trim(),
        'address': _addressController.text.trim(),
        'state': _selectedState,
        'city': _selectedCity,
        'postcode': _postcodeController.text.trim(),
        'shopName': _shopNameController.text.trim(),
        'shopAddress': _shopAddressController.text.trim(),
        'shopState': _selectedShopState,
        'shopCity': _selectedShopCity,
        'shopPostcode': _shopPostcodeController.text.trim(),
        'instagram': _instagramController.text.trim(),
        'facebook': _facebookController.text.trim(),
        'tiktok': _tiktokController.text.trim(),
        'profileImage': imageUrl,
      };

      await _userService.updateUserProfile(user.uid, data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating profile: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Back Button
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1.5,
                            ),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.black,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Page Title
                        const Center(
                          child: Text(
                            "Edit Profile",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Profile Image
                        Center(
                          child: Stack(
                            children: [
                              ClipOval(
                                child: _imageFile != null
                                    ? Image.file(
                                        _imageFile!,
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                      )
                                    : (_currentImageUrl != null &&
                                            _currentImageUrl!.isNotEmpty
                                        ? Image.network(
                                            _currentImageUrl!,
                                            width: 120,
                                            height: 120,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) => Container(
                                                  width: 120,
                                                  height: 120,
                                                  color: Colors.grey[300],
                                                  child: const Icon(
                                                    Icons.person,
                                                    size: 60,
                                                  ),
                                                ),
                                          )
                                        : Container(
                                            width: 120,
                                            height: 120,
                                            color: Colors.grey[300],
                                            child: const Icon(
                                              Icons.person,
                                              size: 60,
                                            ),
                                          )),
                              ),

                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFF5C857),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.edit,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Section: Entrepreneur Biodata
                        const Text(
                          "Entrepreneur Biodata",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _textField("First Name", _firstNameController),
                        _textField("Last Name", _lastNameController),
                        _textField(
                          "Identification Number",
                          _idNumberController,
                        ),
                        _textField("Contact Number", _contactNumberController),
                        _textField("Address", _addressController),
                        _dropdown(
                          "Choose State",
                          _states,
                          _selectedState,
                          (val) => setState(() {
                            _selectedState = val;
                            _selectedCity = null; // Reset city when state changes
                          }),
                        ),
                        _dropdown(
                          "Choose City",
                          _getCitiesForState(_selectedState),
                          _selectedCity,
                          (val) => setState(() => _selectedCity = val),
                        ),
                        _textField("Postcode", _postcodeController),

                        const SizedBox(height: 32),

                        // Section: Shop Information
                        const Text(
                          "Shop Information",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _textField("Shop Name", _shopNameController),
                        _textField("Shop Address", _shopAddressController),
                        _dropdown(
                          "Choose State",
                          _states,
                          _selectedShopState,
                          (val) => setState(() {
                            _selectedShopState = val;
                            _selectedShopCity =
                                null; // Reset shop city when state changes
                          }),
                        ),
                        _dropdown(
                          "Choose City",
                          _getCitiesForState(_selectedShopState),
                          _selectedShopCity,
                          (val) => setState(() => _selectedShopCity = val),
                        ),
                        _textField("Postcode", _shopPostcodeController),

                        const SizedBox(height: 32),

                        // Section: Social Media
                        const Text(
                          "Social Media",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _textField("Instagram link", _instagramController),
                        _textField("Facebook link", _facebookController),
                        _textField("Tiktok link", _tiktokController),

                        const SizedBox(height: 24),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF427662),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _saveProfile,
                            child: const Text(
                              "Save",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _textField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: label,
          filled: true,
          fillColor: const Color(0xFFF2F2F2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          if (label == "First Name" || label == "Last Name") {
            if (value == null || value.isEmpty) return 'Required';
          }
          return null;
        },
      ),
    );
  }

  Widget _dropdown(
    String label,
    List<String> items,
    String? value,
    Function(String?) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(label, style: TextStyle(color: Colors.grey.shade600)),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          items: items.map((String item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
