import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/user_provider.dart';
//import 'package:cached_network_image/cached_network_image.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _jobController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  @override
  void initState() {
    super.initState();
    final provider = Provider.of<UserProvider>(context, listen: false);
    provider.fetchUsers(); 
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("TASK ReqRes API CRUD")),
      body: provider.loading
          ? _buildShimmer()
          : Column(
              children: [
                if (provider.error != null)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "Error: ${provider.error}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: provider.users.length,
                    itemBuilder: (_, i) {
                      final user = provider.users[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(
                            user.avatar.isNotEmpty
                                ? user.avatar
                                : "https://reqres.in/img/faces/7-image.jpg" //"https://via.placeholder.com/150",
                          ),
                        ),
                        title: Text("${user.firstName} ${user.lastName}"),
                        subtitle: Text(user.email),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  _showDialog(provider, user: user),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(
                                provider,
                                user.id,
                                user.firstName,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    onPressed: () => _showDialog(provider),
                    child: const Text("Add User"),
                  ),
                ),
              ],
            ),
    );
  }

  /// Shimmer loading effect
  Widget _buildShimmer() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: const Color.fromARGB(255, 221, 126, 25),
        highlightColor: const Color.fromARGB(255, 136, 27, 129),
        child: ListTile(
          leading: CircleAvatar(radius: 24, backgroundColor: Colors.white),
          title: Container(
            height: 10,
            color: const Color.fromARGB(255, 75, 189, 182),
            margin: const EdgeInsets.symmetric(vertical: 4),
          ),
          subtitle: Container(
            height: 10,
            color: const Color.fromARGB(255, 42, 112, 166),
            margin: const EdgeInsets.symmetric(vertical: 4),
          ),
        ),
      ),
    );
  }
  //show dialog for snakbar

  void _showSnackBar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: const Duration(seconds: 2),
        content: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 163, 42, 170),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.white, // const Color.fromARGB(66, 225, 219, 219),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              msg,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: Colors.black),
            ),
          ),
        ),
      ),
    );
  }

  /// Add or Update User Dialog
  void _showDialog(UserProvider provider, {dynamic user}) {
    if (user != null) {
      _nameController.text = user.firstName;
      _jobController.text = user.lastName;
      _emailController.text = user.email;
    } else {
      _nameController.clear();
      _jobController.clear();
      _emailController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(user != null ? "Update User" : "Add User"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: _jobController,
              decoration: const InputDecoration(labelText: "Job"),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              final job = _jobController.text.trim();
              final email = _emailController.text.trim();
              if (name.isEmpty || job.isEmpty || email.isEmpty) return;

              if (user != null) {
                await provider.updateUser(user.id, name, job, email);
                Navigator.pop(context);
                _showSnackBar(context, " ${name} updated successfully");
              } else {
                await provider.addUser(name, job, email);
                Navigator.pop(context);
                _showSnackBar(context, " ${name} added successfully");
              }

              Navigator.pop(context);
            },
            child: Text(user != null ? "Update" : "Add"),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(UserProvider provider, String id, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Delete "),
        content: Text("Are you sure you want to delete $name?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await provider.deleteUser(id);
              Navigator.pop(context);
              _showSnackBar(context, "${name} deleted successfully");
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
