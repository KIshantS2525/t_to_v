// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:in_app_purchase/in_app_purchase.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class SubscriptionPopup extends StatefulWidget {
//   final Function(String) onPlanSelected;

//   const SubscriptionPopup({Key? key, required this.onPlanSelected})
//       : super(key: key);

//   @override
//   State<SubscriptionPopup> createState() => _SubscriptionPopupState();
// }

// class _SubscriptionPopupState extends State<SubscriptionPopup> {
//   String? selectedPlan; // ⬅️ no default now

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       insetPadding: const EdgeInsets.all(16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Container(
//         decoration: BoxDecoration(
//           color: const Color.fromARGB(255, 199, 230, 238),
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Close Button
//                 Align(
//                   alignment: Alignment.topRight,
//                   child: IconButton(
//                     icon: const Icon(Icons.close, color: Colors.black87),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ),

//                 const SizedBox(height: 4),

//                 // Title
//                 const Text(
//                   "Go Premium",
//                   style: TextStyle(
//                     fontSize: 28,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 const Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 20),
//                   child: Text(
//                     "Unlock unlimited summarizers, smart OCR scans, AI-powered voice swaps & more!",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 18,
//                       color: Color.fromARGB(255, 76, 75, 75),
//                       height: 1.4,
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // Illustration
//                 SizedBox(
//                   height: 100,
//                   child: Image.asset("assets/image.png", fit: BoxFit.contain),
//                 ),

//                 const SizedBox(height: 20),

//                 // Subscription Plans
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     // Monthly Plan
//                     GestureDetector(
//                       onTap: () {
//                         setState(() => selectedPlan = "monthly");
//                       },
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 300),
//                         curve: Curves.easeInOut,
//                         width: selectedPlan == "monthly" ? 150 : 130,
//                         height: selectedPlan == "monthly" ? 170 : 150,
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: selectedPlan == "monthly"
//                                 ? Colors.white
//                                 : Colors.white38,
//                             width: selectedPlan == "monthly" ? 2 : 1,
//                           ),
//                           color: selectedPlan == "monthly"
//                               ? Colors.white
//                               : Colors.transparent,
//                           boxShadow: selectedPlan == "monthly"
//                               ? [
//                                   BoxShadow(
//                                     color: Colors.black26,
//                                     blurRadius: 6,
//                                     spreadRadius: 2,
//                                     offset: const Offset(0, 2),
//                                   )
//                                 ]
//                               : [],
//                         ),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: const [
//                             Text("₹9",
//                                 style: TextStyle(
//                                     fontSize: 28, fontWeight: FontWeight.bold)),
//                             SizedBox(height: 6),
//                             Text("Monthly",
//                                 style: TextStyle(
//                                     fontSize: 14, color: Colors.black54)),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 16),

//                     // Yearly Plan
//                     GestureDetector(
//                       onTap: () {
//                         setState(() => selectedPlan = "yearly");
//                       },
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 300),
//                         curve: Curves.easeInOut,
//                         width: selectedPlan == "yearly" ? 150 : 110,
//                         height: selectedPlan == "yearly" ? 170 : 180,
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: selectedPlan == "yearly"
//                                 ? Colors.white
//                                 : Colors.white38,
//                             width: selectedPlan == "yearly" ? 2 : 1,
//                           ),
//                           color: selectedPlan == "yearly"
//                               ? Colors.white
//                               : Colors.transparent,
//                           boxShadow: selectedPlan == "yearly"
//                               ? [
//                                   BoxShadow(
//                                     color: Colors.black26,
//                                     blurRadius: 6,
//                                     spreadRadius: 2,
//                                     offset: const Offset(0, 2),
//                                   )
//                                 ]
//                               : [],
//                         ),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: const [
//                             Text(
//                               "MOST POPULAR",
//                               style: TextStyle(
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black,
//                               ),
//                             ),
//                             SizedBox(height: 6),
//                             Text("₹25",
//                                 style: TextStyle(
//                                     fontSize: 28, fontWeight: FontWeight.bold)),
//                             SizedBox(height: 6),
//                             Text("Yearly",
//                                 style: TextStyle(
//                                     fontSize: 14, color: Colors.black54)),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 30),

//                 // Buy Now Button
//                 SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF858DF8),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     onPressed: () async {
//   if (selectedPlan == null) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Please select a plan first")),
//     );
//     return;
//   }

//   // ✅ 1. Get product ID for in-app purchase
//   String productId =
//       selectedPlan == "monthly" ? "your_monthly_product_id" : "your_yearly_product_id";

//   // ✅ 2. Request purchase
//   final InAppPurchase iap = InAppPurchase.instance;
//   final bool available = await iap.isAvailable();
//   if (!available) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Store not available")),
//     );
//     return;
//   }

//   // Fetch product details
//   final ProductDetailsResponse response =
//       await iap.queryProductDetails({productId});
//   if (response.notFoundIDs.isNotEmpty) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Product not found")),
//     );
//     return;
//   }

//   final ProductDetails productDetails = response.productDetails.first;

//   // Start purchase
//   final PurchaseParam purchaseParam = PurchaseParam(productDetails: productDetails);
//   iap.buyNonConsumable(purchaseParam: purchaseParam);

//   // ✅ 3. After successful purchase, write to Firestore
//   final user = FirebaseAuth.instance.currentUser;
//   if (user != null) {
//     await FirebaseFirestore.instance
//         .collection("subscriptions")
//         .doc(user.email) // 📌 document = user email
//         .set({
//       "plan": selectedPlan,
//       "startDate": DateTime.now(),
//     }, SetOptions(merge: true));
//   }

//   Navigator.pop(context);
//   widget.onPlanSelected(selectedPlan!);
// },
//                     child: const Text(
//                       "BUY NOW",
//                       style: TextStyle(fontSize: 18, color: Colors.white),
//                     ),
//                   ),
//                 )
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ✅ Callable function
// Future<void> showSubscriptionPopup(
//   BuildContext context,
//   Function(String) onPlanSelected,
// ) async {
//   await showDialog(
//     context: context,
//     barrierDismissible: false, // must choose plan
//     builder: (BuildContext context) {
//       return SubscriptionPopup(
//         onPlanSelected: onPlanSelected,
//       );
//     },
//   );
// }

