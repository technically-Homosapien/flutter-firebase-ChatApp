import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/auth_provider.dart';
import 'chat_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<ChatAuthProvider>();
    final currentUser = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
            },
          ),
        ],
      ),
      // This stream listens to the 'users' collection in real-time
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading users'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final userData = users[index].data() as Map<String, dynamic>;

              // We don't want to show the current logged-in user in their own chat list!
              if (userData['uid'] == currentUser?.uid) {
                return const SizedBox.shrink();
              }

              // --- THE FIX ---
              // Smart check: looks for displayName, then name, then falls back to email prefix
              final String displayTitle = (userData['displayName'] != null && userData['displayName'].toString().trim().isNotEmpty)
                  ? userData['displayName']
                  : (userData['name'] != null && userData['name'].toString().trim().isNotEmpty)
                  ? userData['name']
                  : (userData['email']?.split('@')[0] ?? 'Unknown');

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.teal.shade100,
                  child: const Icon(Icons.person, color: Colors.teal),
                ),
                title: Text(
                  displayTitle, // Using our smart variable here
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(userData['email'] ?? ''),
                trailing: const Icon(Icons.chat_bubble_outline, size: 20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        receiverId: userData['uid'],
                        receiverName: displayTitle, // And using it here so the Chat Screen App Bar is correct!
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}