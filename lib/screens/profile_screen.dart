import 'package:flutter/material.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:wisata_candi_drewww/widgets/profile_info_item.dart';
import 'package:provider/provider.dart';
import 'package:wisata_candi_drewww/providers/favorite_provider.dart';
import 'package:wisata_candi_drewww/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // TODO: 1. Deklarasikan variabel
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool signedIn = prefs.getBool('isSignedIn') ?? false;
    final data = await _retrieveAndDecryptDataFromPrefs(prefs);
    final String savedUsername = data['username'] ?? '';
    final String savedFullName = data['name'] ?? '';

    if (!mounted) return;
    setState(() {
      isSignedIn = signedIn;
      userName = signedIn ? savedUsername : '';
      fullName = signedIn ? savedFullName : '';
      favoriteCandiCount = context.read<FavoriteProvider>().count;
    });
  }

  Future<Map<String, String>> _retrieveAndDecryptDataFromPrefs(
    SharedPreferences prefs,
  ) async {
    final keyString = prefs.getString('key');
    final ivString = prefs.getString('iv');
    final encryptedName = prefs.getString('name');
    final encryptedUsername = prefs.getString('username');

    if (keyString == null ||
        ivString == null ||
        encryptedName == null ||
        encryptedUsername == null ||
        keyString.isEmpty ||
        ivString.isEmpty ||
        encryptedName.isEmpty ||
        encryptedUsername.isEmpty) {
      return {};
    }

    try {
      final encrypter = encrypt.Encrypter(
        encrypt.AES(encrypt.Key.fromBase64(keyString)),
      );
      final iv = encrypt.IV.fromBase64(ivString);
      return {
        'name': encrypter.decrypt64(encryptedName, iv: iv),
        'username': encrypter.decrypt64(encryptedUsername, iv: iv),
      };
    } catch (_) {
      return {};
    }
  }

  // TODO: 5. Implementasi fungsi signIn
  void signIn() {
    Navigator.pushNamed(context, '/signin').then((_) {
      _loadUserData();
    });
  }

  // TODO: 6. Implementasi fungsi signOut
  // TODO: 6. Implementasi fungsi signOut
  Future<void> signOut() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.setString('name', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');
    context.read<AuthProvider>().signOut();

    if (!mounted) return;
    setState(() {
      isSignedIn = false;
      userName = '';
      fullName = '';
      favoriteCandiCount = 0;
    });
  }

  void _editFullName() {
    TextEditingController controller = TextEditingController(text: fullName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah Nama Lengkap'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updatedName = controller.text.trim();
                if (updatedName.isEmpty) return;
                final prefs = await SharedPreferences.getInstance();
                final keyString = prefs.getString('key');
                final ivString = prefs.getString('iv');
                if (keyString == null ||
                    ivString == null ||
                    keyString.isEmpty ||
                    ivString.isEmpty)
                  return;
                final encrypter = encrypt.Encrypter(
                  encrypt.AES(encrypt.Key.fromBase64(keyString)),
                );
                final iv = encrypt.IV.fromBase64(ivString);
                await prefs.setString(
                  'name',
                  encrypter.encrypt(updatedName, iv: iv).base64,
                );
                setState(() {
                  fullName = updatedName;
                });
                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoriteCount = context.watch<FavoriteProvider>().count;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // Latar Belakang Warna Ungu
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // TODO: 2. Buat ProfileHeader
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 200 - 50),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const CircleAvatar(
                            radius: 50,
                            backgroundImage: AssetImage(
                              'images/placeholder_image.png',
                            ),
                          ),
                        ),
                        if (isSignedIn)
                          IconButton(
                            onPressed: () {},
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // TODO: 3. Buat ProfileInfo
                const SizedBox(height: 20),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.lock,
                  label: 'Pengguna',
                  value: userName,
                  iconColor: Colors.amber,
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.person,
                  label: 'Nama',
                  value: fullName,
                  showEditIcon: isSignedIn,
                  onEditPressed:
                      _editFullName, //() => debugPrint('Icon edit ditekan'),
                  iconColor: Colors.blue,
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.favorite,
                  label: 'Favorit',
                  value: favoriteCandiCount > 0 ? '$favoriteCandiCount' : '',
                  iconColor: Colors.red,
                ),

                // TODO: 4. Buat ProfileActions
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 20),
                (isSignedIn || auth.isSignedIn)
                    ? TextButton(
                        onPressed: signOut,
                        child: const Text('Sign Out'),
                      )
                    : TextButton(
                        onPressed: signIn,
                        child: const Text('Sign In'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
