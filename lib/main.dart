import 'package:flutter/material.dart';
import 'package:wtf_picture_to_chat_gemini/picture_chatbot_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: ImageChat(),
    );
  }
}

// https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=AIzaSyDzjoXdGSCGj9awl0vgCQa1JFfeI5XYaiI

// Sends the image and prompt to the Api and fetches a response
// Future<void> generateResponse() async {
//   // Exit if no image is selected
//   if (pickedImage == null || pickedImage!.bytes == null) return;
//   setState(() {
//     isLoading = true;
//     responseMessage = '';
//     promptController.clear();
//   });
//   try {
//     // create a request payload
//     final requestPayLoad = {
//       "contents" : [
//         {
//           "parts" : [
//             {
//               "text" : promptController.text
//             }, // include the user-entered prompt
//             {
//               "inlineData" : {
//                 "mimeType" : "image/jpeg", // image type
//                 "data" : base64.encode(pickedImage!.bytes!), // convert to image base 64
//               }
//             }
//           ]
//         }
//       ]
//     };