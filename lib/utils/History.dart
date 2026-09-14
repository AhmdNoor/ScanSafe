// ignore_for_file: file_names, deprecated_member_use, use_build_context_synchronously, unnecessary_to_list_in_spreads

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../color/text_style.dart';
import '../service/Ingredients.dart';
import 'preview.dart';

class HistoryViewerWithDropdown extends StatefulWidget {
  const HistoryViewerWithDropdown({super.key});

  @override
  State<HistoryViewerWithDropdown> createState() =>
      _HistoryViewerWithDropdownState();
}

class _HistoryViewerWithDropdownState extends State<HistoryViewerWithDropdown>
    with WidgetsBindingObserver {
  List<QueryDocumentSnapshot<Map<String, dynamic>>>? _cachedDocs;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  bool _isInitialLoad = true;
  final Set<String> _expandedCards = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadInitialData();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshData();
    }
  }

  Future<void> _loadInitialData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Use get() instead of snapshots() for initial load to get all data at once
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('history')
          .orderBy('timestamp', descending: true)
          .get();

      if (mounted) {
        setState(() {
          _cachedDocs = snapshot.docs;
          _isInitialLoad = false;
        });

        // Now listen for real-time updates
        _setupRealTimeListener(user.uid);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isInitialLoad = false;
        });
      }
    }
  }

  void _setupRealTimeListener(String userId) {
    _subscription?.cancel();
    _subscription = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('history')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
          if (mounted && !_isInitialLoad) {
            setState(() {
              _cachedDocs = snapshot.docs;
            });
          }
        });
  }

  Future<void> _refreshData() async {
    setState(() {
      _isInitialLoad = true;
      _cachedDocs = null;
      _expandedCards.clear();
    });

    await _loadInitialData();
  }

  void _showEditDialog(
    BuildContext context,
    String userId,
    String docId,
    String currentName,
  ) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Product Name"),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Enter new product name",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all(Color(0xFF14D87A)),
              ),
              onPressed: () async {
                final newName = controller.text.trim();
                if (newName.isNotEmpty) {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(userId)
                      .collection('history')
                      .doc(docId)
                      .update({'name': newName});
                  Navigator.pop(context);
                }
              },
              child: const Text("Save", style: AppTextStyles.label),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Text("User not logged in");

    // Show loading state
    if (_isInitialLoad || _cachedDocs == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              "Loading your scan history...",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    // Show empty state
    if (_cachedDocs!.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "No scan history yet",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 8),
            Text(
              "Start scanning products to see your history here!",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Show the data with smooth animations
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          ..._cachedDocs!.asMap().entries.map((entry) {
            final index = entry.key;
            final doc = entry.value;
            final data = doc.data();
            final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
            final keyword = data['keyword'] ?? '';
            final name = data['name'] ?? '';

            final displayTitle = name.isNotEmpty
                ? name
                : (keyword.isNotEmpty
                      ? keyword
                      : (timestamp != null
                            ? "${timestamp.toLocal()}".split('.')[0]
                            : "Unnamed Scan"));

            return AnimatedContainer(
              duration: Duration(milliseconds: 300 + (index * 100)),
              curve: Curves.easeOutBack,
              transform: Matrix4.translationValues(0.0, 0.0, 0.0),
              child: AnimatedOpacity(
                duration: Duration(milliseconds: 500 + (index * 100)),
                opacity: 1.0,
                child: Card(
                  color: const Color(0xFFEFFCF4),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 2),
                    onExpansionChanged: (expanded) {
                      setState(() {
                        if (expanded) {
                          _expandedCards.add(doc.id);
                        } else {
                          _expandedCards.remove(doc.id);
                        }
                      });
                    },
                    title: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: IconButton(
                        icon: const Icon(
                          Icons.edit_note,
                          size: 35,
                          color: Colors.black,
                        ),
                        onPressed: () {
                          _showEditDialog(context, user.uid, doc.id, name);
                        },
                      ),
                      title: Text(
                        displayTitle,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: timestamp != null
                          ? Text(
                              "${timestamp.day}/${timestamp.month}/${timestamp.year} at ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            )
                          : null,
                    ),
                    children: [
                      // Only load content when expanded to improve performance
                      if (_expandedCards.contains(doc.id))
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            children: [
                              OcrOutputBox(userId: user.uid, docId: doc.id),
                              const SizedBox(height: 12),
                              IngredientAnalysisBox(
                                userId: user.uid,
                                docId: doc.id,
                              ),
                            ],
                          ),
                        )
                      else
                        // Show placeholder for collapsed state
                        const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: Text(
                            "Tap to expand and view details...",
                            style: TextStyle(
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
