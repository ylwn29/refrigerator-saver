import SwiftUI

// This struct now wraps UIImagePickerController, which can handle both
// the photo library and the camera.
struct ImagePicker: UIViewControllerRepresentable {
    
    // The source of the image (camera or photo library).
    var sourceType: UIImagePickerController.SourceType
    
    // Binding to the image that will be selected or captured.
    @Binding var selectedImage: UIImage?
    
    // The coordinator will handle delegate methods for the picker.
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // Creates the UIImagePickerController.
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }

    // We don't need to update the controller.
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    // The Coordinator class handles communication from the picker.
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        // This delegate method is called when the user finishes with the picker.
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            // Safely get the selected image.
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            
            // Dismiss the picker.
            picker.dismiss(animated: true)
        }
        
        // This is called if the user cancels.
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

