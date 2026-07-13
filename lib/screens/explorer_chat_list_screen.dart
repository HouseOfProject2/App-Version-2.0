// FULL FILE — EXPLORER CHAT LIST (HEADER REMOVED CLEAN VERSION)

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'explorer_chat_screen.dart';

class ExplorerChatListScreen extends StatefulWidget {
  const ExplorerChatListScreen({super.key});

  @override
  State<ExplorerChatListScreen> createState() =>
      _ExplorerChatListScreenState();
}

class _ExplorerChatListScreenState
    extends State<ExplorerChatListScreen> {

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Set<String> selectedChats = {};
  bool isSelectionMode = false;

  @override
  Widget build(BuildContext context) {

    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("Not logged in"),
        ),
      );
    }

    return Scaffold(

      backgroundColor: const Color(0xFFF5F7FB),

      body: Column(
        children: [

          // 🔥 ONLY STATUS BAR SPACE (NO HEADER TEXT)
          Container(
            height: MediaQuery.of(context).padding.top + 10,
            width: double.infinity,
            color: const Color(0xFF265DF5),
          ),

          // 🔥 CHAT LIST STARTS DIRECTLY
          Expanded(
            child: StreamBuilder<QuerySnapshot>(

              stream: firestore
                  .collection("conversations")
                  .where(
                    "explorerId",
                    isEqualTo: user.uid,
                  )
                  .snapshots(),

              builder: (context, snapshot) {

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Error: ${snapshot.error}",
                    ),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: Text("No data"),
                  );
                }

                final docs = snapshot.data!.docs;

                final filteredDocs = docs.where((doc) {

                  final data =
                      doc.data() as Map<String, dynamic>;

                  return data["isDeletedByExplorer"] == false &&
                      data["isArchivedByExplorer"] == false;

                }).toList();

                filteredDocs.sort((a, b) {

                  final aTime = a["lastMessageTime"];
                  final bTime = b["lastMessageTime"];

                  if (aTime == null || bTime == null) {
                    return 0;
                  }

                  return (bTime as Timestamp)
                      .compareTo(aTime as Timestamp);

                });

                if (filteredDocs.isEmpty) {
                  return const Center(
                    child: Text("No chats yet"),
                  );
                }

                Map<String, List<Map<String, dynamic>>> grouped =
                    {};

                for (var doc in filteredDocs) {

                  final data =
                      doc.data() as Map<String, dynamic>;

                  final chatData = {
                    ...data,
                    "conversationId": doc.id,
                  };

                  final projectId =
                      data["projectId"] ?? "default";

                  grouped.putIfAbsent(
                    projectId,
                    () => [],
                  );

                  grouped[projectId]!.add(chatData);
                }

                return ListView(
                  padding: const EdgeInsets.all(12),

                  children: grouped.entries.map((entry) {

                    final chats = entry.value;

                    chats.sort((a, b) {

                      final aPin =
                          a["important"] == true ? 1 : 0;
                      final bPin =
                          b["important"] == true ? 1 : 0;

                      return bPin.compareTo(aPin);

                    });

                    final projectTitle =
                        chats.first["projectTitle"] ??
                            "Project";

                    int totalUnread = 0;

                    for (var c in chats) {
                      totalUnread +=
                          (c["unreadCountExplorer"] ?? 0)
                              as int;
                    }

                    return Container(
                      margin:
                          const EdgeInsets.only(bottom: 14),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(0.03),
                            blurRadius: 10,
                          )
                        ],
                      ),

                      child: ExpansionTile(

                        initiallyExpanded: false,

                        title: Row(
                          children: [

                            Expanded(
                              child: Text(
                                projectTitle,
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),

                            if (totalUnread > 0)
                              Container(
                                padding:
                                    const EdgeInsets.all(6),
                                decoration:
                                    const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  totalUnread.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              )
                          ],
                        ),

                        children: chats.map((chat) {

                          final conversationId =
                              chat["conversationId"];

                          final isSelected =
                              selectedChats.contains(
                                  conversationId);

                          return GestureDetector(

                            onLongPress: () {

                              setState(() {
                                isSelectionMode = true;
                                selectedChats
                                    .add(conversationId);
                              });
                            },

                            onTap: () {

                              if (conversationId == null)
                                return;

                              if (isSelectionMode) {

                                setState(() {

                                  if (isSelected) {
                                    selectedChats.remove(
                                        conversationId);
                                  } else {
                                    selectedChats.add(
                                        conversationId);
                                  }

                                });

                              } else {

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ExplorerChatScreen(
                                      conversationId:
                                          conversationId,
                                      explorerId:
                                          user.uid,
                                    ),
                                  ),
                                );
                              }
                            },

                            child: Container(

                              color: isSelected
                                  ? Colors.blue
                                      .withOpacity(0.1)
                                  : Colors.transparent,

                              child: ListTile(

                                leading: Stack(
                                  children: [

                                    CircleAvatar(
                                      backgroundColor:
                                          Colors.grey
                                              .shade300,
                                      child: const Icon(
                                          Icons.person),
                                    ),

                                    if (chat["important"] ==
                                        true)
                                      const Positioned(
                                        right: 0,
                                        top: 0,
                                        child: Icon(
                                          Icons.star,
                                          color:
                                              Colors.amber,
                                          size: 16,
                                        ),
                                      )
                                  ],
                                ),

                                title: Text(
                                  chat["talentName"] ??
                                      "Talent",
                                ),

                                subtitle: Text(
                                  chat["lastMessage"] ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow
                                      .ellipsis,
                                ),

                                trailing: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .center,
                                  children: [

                                    if ((chat[
                                                "unreadCountExplorer"] ??
                                            0) >
                                        0)
                                      Container(
                                        padding:
                                            const EdgeInsets
                                                .all(6),
                                        decoration:
                                            const BoxDecoration(
                                          color: Colors.red,
                                          shape:
                                              BoxShape.circle,
                                        ),
                                        child: Text(
                                          chat[
                                                  "unreadCountExplorer"]
                                              .toString(),
                                          style:
                                              const TextStyle(
                                            color:
                                                Colors.white,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),

                                    const SizedBox(height: 4),

                                    const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );

                        }).toList(),
                      ),
                    );

                  }).toList(),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}