import 'package:flutter/material.dart';
import 'package:perfume_application/widgets/logout_tile.dart';
import 'package:perfume_application/widgets/profileSkeleton.dart';
import 'package:perfume_application/widgets/profile_tile.dart';
import 'package:perfume_application/widgets/profilecard.dart';
import 'package:perfume_application/widgets/quickaction.dart';
import 'package:perfume_application/widgets/section_tile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> fetchProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;

    final data = await supabase
        .from('users')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return data;
  }

  Future<void> _refresh() async {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Account"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          )
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: fetchProfile(),
        builder: (context, snapshot) {
          // 🔄 Loading state (better UX than blank)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const ProfileSkeleton();
          }

          // ❌ Error state
          if (snapshot.hasError) {
            return Center(
              child: Text("Something went wrong"),
            );
          }

          // ⚠️ No data
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("No profile found"));
          }

          final user = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ProfileCard(user: user),
                const SizedBox(height: 20),
                const QuickActions(),
                const SizedBox(height: 20),

                const SectionTitle(title: "Orders"),
                ProfileTile(icon: Icons.shopping_bag, title: "My Orders"),
                ProfileTile(icon: Icons.local_shipping, title: "Track Orders"),
                ProfileTile(icon: Icons.assignment_return, title: "Returns"),

                const SizedBox(height: 20),
                const SectionTitle(title: "Account"),
                ProfileTile(icon: Icons.location_on, title: "Addresses"),
                ProfileTile(icon: Icons.payment, title: "Payment Methods"),

                const SizedBox(height: 20),
                const SectionTitle(title: "Support"),
                ProfileTile(icon: Icons.help, title: "Help Center"),
                ProfileTile(icon: Icons.contact_support, title: "Contact Us"),

                const SizedBox(height: 20),
                const SectionTitle(title: "Settings"),
                ProfileTile(icon: Icons.notifications, title: "Notifications"),
                ProfileTile(icon: Icons.lock, title: "Privacy"),

                const SizedBox(height: 20),
                const LogoutTile(),
              ],
            ),
          );
        },
      ),
    );
  }
  
}