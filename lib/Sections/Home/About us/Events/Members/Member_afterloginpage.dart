import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ngo_website/Sections/Home/About%20us/Events/Members/addmemberpage.dart';
import 'package:ngo_website/constraints/all_colors.dart';

class AfterLoginPage extends StatelessWidget {
  const AfterLoginPage({super.key});

  // ===================== FIREBASE STREAM =====================
  Widget membersStream() {
    return Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Member_collection')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No members found"));
          }

          return ListView.separated(
            itemCount: snapshot.data!.docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final member = Member.fromFirestore(
                doc.id,
                doc.data() as Map<String, dynamic>,
              );
              return _memberRow(context, member);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AllColors.secondaryColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back),
                  SizedBox(width: 6),
                  Text("Back"),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "BCS Members",
                  style: GoogleFonts.inter(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.search),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AllColors.primaryColor,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => AddMemberPage(),
                        );
                      },
                      child: Text(
                        "Add Member",
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          color: AllColors.secondaryColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            membersStream(),
          ],
        ),
      ),
    );
  }

  // ===================== MEMBER ROW =====================
  Widget _memberRow(BuildContext context, Member member) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: member.image.isNotEmpty
                ? NetworkImage(member.image)
                : null,
            child: member.image.isEmpty ? const Icon(Icons.person) : null,
          ),
          const SizedBox(width: 20),
          SizedBox(width: 120, child: Text(member.name)),
          const SizedBox(width: 10),

          const Icon(Icons.phone, size: 18),
          const SizedBox(width: 6),
          SizedBox(width: 110, child: Text(member.phone)),

          const SizedBox(width: 20),
          const Icon(Icons.public, size: 18),
          const SizedBox(width: 6),
          SizedBox(width: 120, child: Text(member.place)),

          const SizedBox(width: 20),
          const Icon(Icons.login, size: 18),
          const SizedBox(width: 6),
          Text(member.checkIn),

          const SizedBox(width: 30),
          const Icon(Icons.logout, size: 18),
          const SizedBox(width: 6),
          Text(member.checkOut),

          const Spacer(),

          IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showDeleteDialog(context, member.id),
          ),
        ],
      ),
    );
  }

  //Delete
  void _showDeleteDialog(BuildContext context, String memberId) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(8),
          ),
          backgroundColor: AllColors.secondaryColor,
          child: SizedBox(
            width: 420,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            ),
          ),
        );
      },
    );
  }
}
// ===================== DELETE DIALOG =====================
//   void _showDeleteDialog(BuildContext context, String memberId) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Delete Member"),
//         content: const Text("Are you sure you want to delete this member?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               await FirebaseFirestore.instance
//                   .collection('Member_collection')
//                   .doc(memberId)
//                   .delete();
//               Navigator.pop(context);
//             },
//             child: const Text("DELETE"),
//           ),
//         ],
//       ),
//     );
//   }
// }

// ===================== MEMBER MODEL =====================
class Member {
  final String id;
  final String name;
  final String phone;
  final String place;
  final String checkIn;
  final String checkOut;
  final String image;

  Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.place,
    required this.checkIn,
    required this.checkOut,
    required this.image,
  });

  factory Member.fromFirestore(String id, Map<String, dynamic> data) {
    return Member(
      id: id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      place: data['state'] ?? data['place'] ?? '',
      checkIn: data['arrivalDate'] != null
          ? (data['arrivalDate'] as Timestamp).toDate().toString().split(' ')[0]
          : '',
      checkOut: data['exitDate'] != null
          ? (data['exitDate'] as Timestamp).toDate().toString().split(' ')[0]
          : '',
      image: data['image'] ?? '',
    );
  }
}
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ngo_website/Sections/Home/About%20us/Events/Members/Member_List_page.dart';
// import 'package:ngo_website/Sections/Home/About%20us/Events/Members/addmemberpage.dart';
// import 'package:ngo_website/constraints/all_colors.dart';

// class AfterLoginPage extends StatelessWidget {
//   final String? memberId;
//   const AfterLoginPage({super.key, this.memberId});

//   // =====================FIREBASE STREAM==================
//   Widget membersStream() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('Member_collection')
//           .where('createdAt', isNull: false)
//           .orderBy('createdAt', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         if (snapshot.hasError) {
//           return Center(child: Text("Error: ${snapshot.error}"));
//         }

//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return const Center(child: Text("No members found"));
//         }

//         return ListView.separated(
//           itemCount: snapshot.data!.docs.length,
//           separatorBuilder: (_, __) => const Divider(height: 1),
//           itemBuilder: (context, index) {
//             final data =
//                 snapshot.data!.docs[index].data() as Map<String, dynamic>;
//             final member = Member.fromMap(data);
//             return _memberRow(context, member);
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AllColors.secondaryColor,
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // BACK
//             InkWell(
//               onTap: () => Navigator.pop(context),
//               child: const Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.arrow_back),
//                   SizedBox(width: 6),
//                   Text("Back"),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 24),

//             // HEADER
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   "BCS Members checking ",
//                   style: GoogleFonts.inter(
//                     fontSize: 40,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 Row(
//                   children: [
//                     const Icon(Icons.search),
//                     const SizedBox(width: 16),
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AllColors.primaryColor,
//                       ),
//                       onPressed: () {
//                         showDialog(
//                           context: context,
//                           builder: (_) => AddMemberPage(),
//                         );
//                       },
//                       child: Text(
//                         "Add Member",
//                         style: GoogleFonts.inter(
//                           fontSize: 18,
//                           color: AllColors.secondaryColor,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),

//             const SizedBox(height: 30),
//             membersStream(),
//           ],
//         ),
//       ),
//     );
//   }

//   //MEMBER ROW (UI SAME)
//   Widget _memberRow(BuildContext context, Member member) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 16),
//       child: Row(
//         children: [
//           //MEMBER IMAGE
//           CircleAvatar(
//             radius: 22,
//             backgroundImage: member.image.isNotEmpty
//                 ? NetworkImage(member.image)
//                 : null,
//             child: member.image.isEmpty ? const Icon(Icons.person) : null,
//           ),
//           const SizedBox(width: 20),
//           SizedBox(width: 120, child: Text(member.name)),
//           const SizedBox(width: 10),

//           const Icon(Icons.phone, size: 18),
//           const SizedBox(width: 6),
//           SizedBox(width: 110, child: Text(member.phone)),

//           const SizedBox(width: 20),
//           const Icon(Icons.public, size: 18),
//           const SizedBox(width: 6),
//           SizedBox(width: 120, child: Text(member.place)),

//           const SizedBox(width: 20),
//           const Icon(Icons.login, size: 18),
//           const SizedBox(width: 6),
//           Text(member.checkIn),

//           const SizedBox(width: 30),
//           const Icon(Icons.logout, size: 18),
//           const SizedBox(width: 6),
//           Text(member.checkOut),

//           const Spacer(),
//           //EDIT ICON
//           IconButton(
//             icon: const Icon(Icons.edit_outlined, color: Colors.black),
//             onPressed: () {
//               _showEditMemberDialog(context);
//             },
//           ),
//           const SizedBox(width: 16),
//           //Delete Icon
//           IconButton(
//             onPressed: () {
//               _showDeleteDialog(context);
//             },
//             icon: const Icon(Icons.delete_outline, color: Colors.black),
//           ),
//         ],
//       ),
//     );
//   }

//   // DELETE (BACKEND CONNECTED)
//   void _showDeleteDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (_) {
//         return Dialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//           backgroundColor: Colors.white,
//           child: SizedBox(
//             width: 420,
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // ==== IMAGE ====
//                   Image.asset("assets/image/dustbin.png", height: 120),

//                   const SizedBox(height: 20),

//                   // ==== TITLE ====
//                   Text(
//                     "Delete Member",
//                     style: GoogleFonts.inter(
//                       fontSize: 22,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),

//                   const SizedBox(height: 12),

//                   // ==== CONTENT ====
//                   Text(
//                     "Are you sure you want to delete this member?",
//                     textAlign: TextAlign.center,
//                     style: GoogleFonts.inter(
//                       fontSize: 15,
//                       color: Colors.grey[600],
//                     ),
//                   ),

//                   const SizedBox(height: 28),

//                   // ==== BUTTONS ====
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: Text(
//                           "Cancel",
//                           style: GoogleFonts.inter(
//                             fontSize: 16,
//                             color: Colors.black,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 24),
//                       ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AllColors.primaryColor,
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 28,
//                             vertical: 12,
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         onPressed: () async {
//                           await FirebaseFirestore.instance
//                               .collection('members')
//                               .doc(memberId)
//                               .delete();
//                           Navigator.pop(context);
//                         },
//                         child: Text(
//                           "YES, DELETE",
//                           style: GoogleFonts.inter(
//                             fontSize: 14,
//                             letterSpacing: 1,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// // ========================EDIT DIALOG=====================
// void _showEditMemberDialog(BuildContext context) {
//   String? selectedGender = "Gender";
//   String? selectedState;
//   DateTime? arrivalDate;
//   DateTime? exitDate;

//   // define local states list so the Dropdown can access it
//   final List<String> states = [
//     'Arunachal Pradesh',
//     'Assam',
//     'Bihar',
//     'Karnataka',
//     'Kerala',
//     'Tamil Nadu',
//     'Telangana',
//   ];

//   showDialog(
//     context: context,
//     barrierDismissible: true,
//     builder: (context) {
//       return Dialog(
//         backgroundColor: AllColors.secondaryColor,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: StatefulBuilder(
//           builder: (context, setState) {
//             return SizedBox(
//               width: 520,
//               child: Padding(
//                 padding: const EdgeInsets.all(24),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       //================ HEADER =================
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             "Edit Member",
//                             style: GoogleFonts.inter(
//                               fontSize: 26,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 6),

//                       Text(
//                         "Fill in the details to edit a member.",
//                         style: GoogleFonts.inter(
//                           fontSize: 16,
//                           color: AllColors.thirdColor,
//                         ),
//                       ),

//                       const SizedBox(height: 28),

//                       //================ UPLOAD PHOTO =================
//                       // _label("Upload Photo"),
//                       // const SizedBox(height: 10),

//                       // Container(
//                       //   height: 140,
//                       //   width: double.infinity,
//                       //   decoration: BoxDecoration(
//                       //     color: Colors.grey[100],
//                       //     borderRadius: BorderRadius.circular(12),
//                       //     border: Border.all(color: Colors.grey.shade300),
//                       //   ),
//                       //   child: Column(
//                       //     mainAxisAlignment: MainAxisAlignment.center,
//                       //     children: [
//                       //       const Icon(
//                       //         Icons.cloud_upload_outlined,
//                       //         size: 36,
//                       //         color: Colors.grey,
//                       //       ),
//                       //       const SizedBox(height: 10),
//                       //       Text(
//                       //         "Drag and drop or choose an image",
//                       //         style: GoogleFonts.inter(
//                       //           fontSize: 14,
//                       //           color: Colors.grey,
//                       //         ),
//                       //       ),
//                       //     ],
//                       //   ),
//                       // ),
//                       const SizedBox(height: 24),

//                       //================ NAME =================
//                       _label("Member Name"),
//                       _textField("Edit Member name"),

//                       const SizedBox(height: 20),

//                       //================ PHONE =================
//                       _label("Member Phone Number"),
//                       _textField(
//                         "Edit Member phone number",
//                         keyboardType: TextInputType.phone,
//                       ),
//                       const SizedBox(height: 20),

//                       //================ GENDER =================
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 _label("Gender"),
//                                 DropdownButtonFormField<String>(
//                                   isExpanded: true,
//                                   dropdownColor: Colors.grey[100],
//                                   decoration: _inputDecoration().copyWith(
//                                     filled: true,
//                                     fillColor: Colors.grey[100],
//                                   ),
//                                   hint: const Text(
//                                     "Select Gender",
//                                     style: TextStyle(color: Colors.black54),
//                                   ),
//                                   style: const TextStyle(color: Colors.black),
//                                   items: const [
//                                     DropdownMenuItem(
//                                       value: "Male",
//                                       child: Text("Male"),
//                                     ),
//                                     DropdownMenuItem(
//                                       value: "Female",
//                                       child: Text("Female"),
//                                     ),
//                                     DropdownMenuItem(
//                                       value: "Others",
//                                       child: Text("Others"),
//                                     ),
//                                   ],
//                                   onChanged: (value) {
//                                     setState(() {
//                                       selectedGender = value;
//                                     });
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),

//                           const SizedBox(width: 16),

//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 _label("State/ Hometown"),
//                                 DropdownButtonFormField<String>(
//                                   isExpanded: true,
//                                   dropdownColor: Colors.grey[100],
//                                   decoration: _inputDecoration().copyWith(
//                                     filled: true,
//                                     fillColor: Colors.grey[100],
//                                     floatingLabelBehavior:
//                                         FloatingLabelBehavior.never,
//                                   ),
//                                   hint: const Text(
//                                     "Select State",
//                                     style: TextStyle(color: Colors.black54),
//                                   ),
//                                   style: const TextStyle(color: Colors.black),
//                                   items: states
//                                       .map(
//                                         (state) => DropdownMenuItem<String>(
//                                           value: state,
//                                           child: Text(state),
//                                         ),
//                                       )
//                                       .toList(),
//                                   onChanged: (value) {
//                                     setState(() {
//                                       selectedState = value;
//                                     });
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 24),

//                       //================ ARRIVAL & EXIT =================
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 _label("Arrival Date"),
//                                 _dateBox(arrivalDate, () {
//                                   _openCalendar(
//                                     context,
//                                     arrivalDate,
//                                     (d) => setState(() => arrivalDate = d),
//                                   );
//                                 }),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(width: 16),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 _label("Exit Date"),
//                                 _dateBox(exitDate, () {
//                                   _openCalendar(
//                                     context,
//                                     exitDate,
//                                     (d) => setState(() => exitDate = d),
//                                   );
//                                 }),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 24),

//                       //================ DESCRIPTION =================
//                       _label("Description"),
//                       TextField(
//                         maxLines: 4,
//                         decoration: InputDecoration(
//                           hintText: "Enter a brief description",
//                           filled: true,
//                           fillColor: Colors.grey[100],
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide.none,
//                           ),
//                         ),
//                       ),

//                       const SizedBox(height: 32),

//                       //================ BUTTONS =================
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           SizedBox(
//                             height: 48,
//                             width: 140,
//                             child: OutlinedButton(
//                               style: OutlinedButton.styleFrom(
//                                 side: BorderSide(color: AllColors.primaryColor),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                               ),
//                               onPressed: () => Navigator.pop(context),
//                               child: Text(
//                                 "Cancel",
//                                 style: GoogleFonts.inter(
//                                   color: AllColors.primaryColor,
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 12,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 16),
//                           SizedBox(
//                             height: 48,
//                             width: 160,
//                             child: ElevatedButton(
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AllColors.primaryColor,
//                                 elevation: 0,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                               ),
//                               onPressed: () => Navigator.pop(context),
//                               child: Text(
//                                 "Update Member",
//                                 style: GoogleFonts.inter(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 12,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       );
//     },
//   );
// }

// Widget _label(String text) => Padding(
//   padding: const EdgeInsets.only(bottom: 8),
//   child: Text(
//     text,
//     style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
//   ),
// );
// Widget _textField(
//   String hint, {
//   TextInputType keyboardType = TextInputType.text,
// }) {
//   return TextField(
//     keyboardType: keyboardType,
//     decoration: _inputDecoration(hint: hint),
//   );
// }

// InputDecoration _inputDecoration({String? hint}) => InputDecoration(
//   hintText: hint,
//   filled: true,
//   fillColor: Colors.grey[100],
//   border: OutlineInputBorder(
//     borderRadius: BorderRadius.circular(4),
//     borderSide: BorderSide.none,
//   ),
// );
// Widget _dateBox(DateTime? date, VoidCallback onTap) {
//   return InkWell(
//     onTap: onTap,
//     child: Container(
//       height: 48,
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: Colors.grey[100],
//         borderRadius: BorderRadius.circular(4),
//       ),
//       alignment: Alignment.centerLeft,
//       child: Text(
//         date == null
//             ? "Select date"
//             : "${date.day.toString().padLeft(2, '0')}-"
//                   "${date.month.toString().padLeft(2, '0')}-"
//                   "${date.year}",
//       ),
//     ),
//   );
// }
// //==========================CALENDER ONLY=========================

// void _openCalendar(
//   BuildContext context,
//   DateTime? initialDate,
//   Function(DateTime) onSelected,
// ) {
//   showDialog(
//     context: context,
//     builder: (_) {
//       DateTime tempDate = initialDate ?? DateTime.now();
//       return Dialog(
//         backgroundColor: AllColors.secondaryColor,
//         child: SizedBox(
//           width: 350,
//           height: 420,
//           child: Column(
//             children: [
//               Expanded(
//                 child: CalendarDatePicker(
//                   initialDate: tempDate,
//                   firstDate: DateTime(2000),
//                   lastDate: DateTime(2100),
//                   onDateChanged: (d) => tempDate = d,
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     TextButton(
//                       onPressed: () => Navigator.pop(context),
//                       child: Text("Cancel", style: GoogleFonts.inter()),
//                     ),
//                     const SizedBox(width: 8),
//                     ElevatedButton(
//                       onPressed: () {
//                         onSelected(tempDate);
//                         Navigator.pop(context);
//                       },
//                       child: Text("OK", style: GoogleFonts.inter()),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     },
//   );
// }

// // PAGINATION (UNCHANGED)
// Widget _pagination() {
//   return Container(
//     padding: const EdgeInsets.symmetric(vertical: 12),
//     decoration: BoxDecoration(
//       color: const Color(0xFFEFFAF2),
//       borderRadius: BorderRadius.circular(8),
//     ),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Icon(Icons.arrow_back),
//         const SizedBox(width: 12),
//         ...List.generate(18, (index) {
//           return Container(
//             margin: const EdgeInsets.symmetric(horizontal: 6),
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             decoration: BoxDecoration(
//               color: index == 0 ? AllColors.primaryColor : Colors.transparent,
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Text(
//               "${index + 1}",
//               style: TextStyle(
//                 color: index == 0 ? AllColors.secondaryColor : Colors.black,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           );
//         }),
//         const SizedBox(width: 12),
//         const Icon(Icons.arrow_forward),
//       ],
//     ),
//   );
// }

// //========================= MEMBER MODEL=====================
// class MemberModel {
//   final String name;
//   final String phone;
//   final String place;
//   final String checkIn;
//   final String checkOut;
//   final String image;

//   MemberModel({
//     required this.name,
//     required this.phone,
//     required this.place,
//     required this.checkIn,
//     required this.checkOut,
//     required this.image,
//   });
//   factory MemberModel.fromMap(Map<String, dynamic> data) {
//     return MemberModel(
//       name: data["name"] ?? '',
//       phone: data['phone'] ?? '',
//       place: data['state'] ?? data['place'] ?? '',
//       checkIn: data['arrivalData'] != null
//           ? (data['arrivalDate'] as Timestamp).toDate().toString().split('')[0]
//           : '',
//       checkOut: data['exitDate'] != null
//           ? (data['exitDate'] as Timestamp).toDate().toString().split(' ')[0]
//           : '',
//       image: data['image'] ?? '',
//     );
//   }
//   static FromFirestore(String id, Map<String, dynamic> data) {}
// }
