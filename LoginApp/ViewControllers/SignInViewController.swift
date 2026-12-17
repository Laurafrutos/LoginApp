//
//  ViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 02/12/2026.
//

import UIKit
import FirebaseAuth
import FirebaseCore
import GoogleSignIn

class SignInViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    
    @IBOutlet var keyboardConstraint: NSLayoutConstraint!
    
    private let minimumPasswordLength = 6
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        usernameTextField.keyboardType = .emailAddress
        usernameTextField.autocapitalizationType = .none
        usernameTextField.autocorrectionType = .no
        passwordTextField.isSecureTextEntry = true
        
        if Auth.auth().currentUser != nil {
            navigateToHome()
        }
        
        keyboardConstraint.isActive = false
        registerForKeyboardNotifications()
    }
    
    override func keyboardWillShow(_ notification: Notification) {
        keyboardConstraint.isActive = true
    }

    override func keyboardWillHide(_ notification: Notification) {
        keyboardConstraint.isActive = false
    }
    
    deinit {
        unregisterForKeyboardNotifications()
    }

    @IBAction func signIn(_ sender: Any) {
        let email = (usernameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordTextField.text ?? ""
        
        guard let validationMessage = validateCredentials(email: email, password: password) else {
            Auth.auth().signIn(withEmail: email, password: password) { [weak self] authResult, error in
                guard let self = self else { return }
                
                if let error = error {
                    // Mostrar error al usuario
                    print(error.localizedDescription)
                    self.showAlert(title: "Error al iniciar sesión", message: error.localizedDescription)
                    return
                }
                
                // Navegar a la Home
                print("User signed in succesfully")
                self.navigateToHome()
            }
            return
        }
        
        showAlert(title: "Datos no válidos", message: validationMessage)
    }
    
    @IBAction func signInWithGoogle(_ sender: Any) {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        
        // Create Google Sign In configuration object.
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        // Start the sign in flow!
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                print(error.localizedDescription)
                self.showAlert(title: "Error con Google", message: error.localizedDescription)
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString
            else {
                print("Cannot retrieve user token")
                self.showAlert(title: "Error con Google", message: "No se pudo obtener el token de usuario.")
                return
            }
            
            let credential = GoogleAuthProvider.credential(withIDToken: idToken,
                                                           accessToken: user.accessToken.tokenString)
            self.signIn(with: credential)
        }
    }
    
    func signIn(with credential: AuthCredential) {
        Auth.auth().signIn(with: credential) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                print(error.localizedDescription)
                self.showAlert(title: "Error al iniciar sesión", message: error.localizedDescription)
                return
            }
            
            // Navegar a la Home
            print("User signed in succesfully")
            self.navigateToHome()
        }
    }
    
    func navigateToHome() {
        performSegue(withIdentifier: "NavigateToHome", sender: nil)
    }
    
    // MARK: - Validación y alertas
    
    private func validateCredentials(email: String, password: String) -> String? {
        if email.isEmpty {
            return "Introduce tu correo electrónico."
        }
        if !isValidEmail(email) {
            return "El formato del correo electrónico no es válido."
        }
        if password.isEmpty {
            return "Introduce tu contraseña."
        }
        if password.count < minimumPasswordLength {
            return "La contraseña debe tener al menos \(minimumPasswordLength) caracteres."
        }
        return nil
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return email.range(of: pattern, options: .regularExpression) != nil
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}
