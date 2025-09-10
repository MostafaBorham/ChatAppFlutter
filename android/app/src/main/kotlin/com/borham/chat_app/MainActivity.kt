package com.borham.chat_app

/*import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.google.firebase.firestore.FirebaseFirestore

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.channel/native"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getNativeValue") {
                result.success("Hello from Android Native Code!")
            } else {
                result.notImplemented()
            }
        }
    }
}*/
/*import com.google.firebase.firestore.FirebaseFirestore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example/firestore"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "writeToFirestore") {
                val collection = call.argument<String>("collection")
                val data = call.argument<Map<String, Any>>("data")
                if (collection != null && data != null) {
                    writeToFirestore(collection, data, result)
                } else {
                    result.error("INVALID_ARGUMENTS", "Collection or data is missing", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun writeToFirestore(collection: String, data: Map<String, Any>, result: MethodChannel.Result) {
        val db = FirebaseFirestore.getInstance()
        db.collection(collection)
                .add(data)
                .addOnSuccessListener {
                    result.success("Document added with ID: ${it.id}")
                }
                .addOnFailureListener { e ->
                    result.error("FIRESTORE_ERROR", "Failed to write to Firestore: ${e.message}", null)
                }
    }
}*/
import com.google.firebase.firestore.FirebaseFirestore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example/firestore"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "updateDocument") {
                val collection = call.argument<String>("collection")
                val documentId = call.argument<String>("documentId")
                val data = call.argument<Map<String, Any>>("data")
                if (collection != null && documentId != null && data != null) {
                    updateDocument(collection, documentId, data, result)
                } else {
                    result.error("INVALID_ARGUMENTS", "Invalid collection, document ID, or data", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun updateDocument(
            collection: String,
            documentId: String,
            data: Map<String, Any>,
            result: MethodChannel.Result
    ) {
        val db = FirebaseFirestore.getInstance()
        db.collection(collection).document(documentId).update(data)
                .addOnSuccessListener {
                    result.success("Document updated successfully")
                }
                .addOnFailureListener { e ->
                    result.error("FIRESTORE_ERROR", "Failed to update document: ${e.message}", null)
                }
    }
}
