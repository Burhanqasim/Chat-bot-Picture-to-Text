import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class ImageChat extends StatefulWidget {
  const ImageChat({super.key});

  @override
  State<ImageChat> createState() => _ImageChatState();
}

class _ImageChatState extends State<ImageChat> {
  PlatformFile? pickedImage;  //Holds the selected image from device.
  // Nullable because initially no image is selected.
  // Used in generateResponse() to send the image data.
  String responseMessage = '';
  // Stores text response returned by Gemini API.
  // Displayed in UI after the API call.
  // Indicates if the app is waiting for an API response
  bool isLoading = false;
  // Tracks whether an API call is in progress.
  // Used to prevent multiple calls at the same time.
  // Also controls showing a loading indicator.
  // controls the text input for the prompts
  final TextEditingController promptController = TextEditingController();
  // Replace your API key is actual Api key
  final apiUrl = "https:generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=AIzaSyDzjoXdGSCGj9awl0vgCQa1JFfeI5XYaiI";

  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      // Opens device file picker.
        type: FileType.image, withData: true);
    // type: FileType.image ensures only images can be selected.
    // withData: true loads image bytes into memory.
    // Why bytes? Gemini API requires Base64 image, not file path.

    if(result != null){
      // Update the state with the selected image
      setState(() {
        pickedImage = result.files.first;
        // Checks if user selected a file.
        // Stores the first selected image in pickedImage.
        // Later, pickedImage.bytes will be used to encode into Base64
      });
    }
  }

  // Sends the image and prompt to the Api and fetches a response
  Future<void> generateResponse() async {
    // Async function because HTTP request is network I/O.
    // Returns Future<void> — we don’t need a return value; we update state.
    // Exit if no image is selected
    if (pickedImage == null || pickedImage!.bytes == null) return;
    // Prevents sending request with no image.
    // Stops function early if nothing is selected.
    setState(() {
      isLoading = true;
      responseMessage = '';

    });
    try {
      // create a request payload
      final requestPayLoad = {
        "contents" : [
          // contents → top-level field Gemini expects.
          {
            "parts" : [
              // parts → each content can have text, image, or other media.
              {
                "text" : promptController.text
                // {"text": promptController.text} → sends user prompt.
              }, // include the user-entered prompt
              {
                "inlineData" : {
                  // {"inlineData": {...}} → sends Base64 image.
                  // base64.encode(pickedImage!.bytes!) → converts image to string format Gemini can read.
                  "mimeType" : "image/jpeg", // image type
                  // mimeType → tells API whether image is JPEG, PNG, etc.
                  "data" : base64.encode(pickedImage!.bytes!), // convert to image base 64
                  // If the image format doesn’t match MIME type, API may fail.
                  // If prompt is empty (or cleared early), API will not get the question.
                }
              }
            ]
          }
        ]
      };
      // send the Post request to the API
      final response = await http.post(
        // http.post → sends HTTP POST request.
        // await → waits for server response asynchronously.
        Uri.parse(apiUrl),
        // Uri.parse(apiUrl) → API endpoint including model name + key.
        // specify JSON content type
        headers: {'Content-Type': 'application/json'},
        // headers → tells server “we are sending JSON”.
        // convert request payload to JSON
        body: jsonEncode(requestPayLoad),
        // body → JSON-encoded payload (text + image).
      );
      // Pitfalls:
      // Wrong URL → 404
      // Bad API key → 401 / 403
      // Too many requests → 429
      // Large image / prompt → can exceed token limits
      if(response.statusCode == 200) {
        // statusCode == 200 → request successful.
        // jsonDecode(response.body) → converts JSON string → Dart Map.
        // parse the API response
        final result = jsonDecode(response.body);
        setState(() {
          responseMessage = result["candidates"]?[0]?["content"]?["parts"]?[0]?["text"]
              ?? "No text found";
          promptController.clear();
        });
        // candidates → array of generated results
        // [0] → take first candidate
        // content → contains parts
        // parts[0] → usually the text part
        // text → actual generated response
        // ?? "No text found" → fallback if response is empty.
      } else {
        setState(() {
          responseMessage = "Error: ${response.statusCode}"; // Handle errors
        });
        // Else → store error code in responseMessage.
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error: ${e.toString()}"; // handle exception
      });
      // Catches any runtime exceptions (network errors, JSON errors)
      // Prevents app from crashing
      // Displays error message
    }
    setState(() {
      isLoading = false; // the loading indicator
      // Ensures loader stops even if API fails or throws exception.
      // Optional improvement: use finally block to guarantee cleanup:
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Image Chat App",
          style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Padding(padding: EdgeInsets.all(20.0),
        child: ListView(
          children: [
            // Image display section
            GestureDetector(
              onTap: pickImage,
              child: pickedImage == null ?
              Container(
                height: 340,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Text("Select an Image",
                    style: TextStyle(
                        fontSize: 20,
                        color: Colors.black,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ) : Column(
                children: [
                  // Display the selected image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.memory(pickedImage!.bytes!,
                      height: 340,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                      onPressed: pickImage,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue),
                      child: Text("Select new Image")
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: promptController,
              decoration: InputDecoration(
                hintText: "Enter your Prompt here",
                prefixIcon: Icon(Icons.padding,
                  color: Colors.black,
                ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 20),
            // Generate response button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue),
              onPressed: generateResponse,
              child: Text(
                "Generate Answer",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 30),

            // Display loading indicator or response text
            isLoading ?
            Center(child: CircularProgressIndicator()) :
            Text(
              responseMessage, // Display the API Response
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

// 🔹 FLOW OF LOGIC (HIGH-LEVEL)
//
// User selects an image → stored in pickedImage.
//
// User types a prompt → stored in promptController.
//
// generateResponse() is called:
//
// Check if image exists
//
// Set isLoading = true
//
// Build JSON payload with text + image (Base64)
//
// Send POST request to Gemini API
//
// API responds:
//
// If 200 → decode JSON → extract text → store in responseMessage
//
// If error → store error code/message in responseMessage
//
// Update UI with response text
//
// Reset isLoading = false so user can send another request
//
// 🔹 COMMON LOGIC PITFALLS
//
// Clearing prompt before sending → sends empty prompt.
//
// Not using setState when updating responseMessage → UI won’t refresh.
//
// Wrong API URL / model → 404
//
// Exceeding request quota → 429
//
// Hard-coded MIME type → fails if image format ≠ JPEG
//
// Large images → API may reject request
//
// Not wrapping loading state reset in finally → loader can hang forever.
//
// If you want, I can make a corrected “logic-only” version of your generateResponse() function that avoids 404, 429, and empty prompts, and explain exactly why each line works.