import XCTest

/// Tests covering the Login screen.
/// Risk level: HIGH — login gates all other flows.
final class LoginTests: BaseTest {

    private var loginPage: LoginPage!

    override func setUp() {
        super.setUp()
        loginPage = LoginPage(app: app)
    }

    // MARK: - Happy Path

    func test_validCredentials_navigatesToInventory() {
        let inventoryPage = loginPage.loginWithValidCredentials()
        inventoryPage.assertOnInventoryScreen()
    }

    // MARK: - Negative Paths

    func test_wrongPassword_showsError() {
        loginPage.login(email: TestData.validEmail, password: TestData.invalidPass)
        loginPage.assertErrorVisible()
        loginPage.assertOnLoginScreen()
    }

    func test_wrongEmail_showsError() {
        loginPage.login(email: TestData.invalidEmail, password: TestData.validPassword)
        loginPage.assertErrorVisible()
        loginPage.assertOnLoginScreen()
    }

    func test_emptyFields_showsError() {
        loginPage.signInButton.tap()
        loginPage.assertErrorVisible()
    }

    func test_emptyPassword_showsError() {
        loginPage.login(email: TestData.validEmail, password: "")
        loginPage.assertErrorVisible()
    }

    // MARK: - UX

    func test_errorClearsOnRetypeAfterFailure() {
        // Login with wrong creds first
        loginPage.login(email: TestData.invalidEmail, password: TestData.invalidPass)
        loginPage.assertErrorVisible()
        // Start retyping — error should clear
        loginPage.emailField.tap()
        loginPage.emailField.clearAndTypeText(TestData.validEmail)
        assertNotExists(loginPage.errorLabel, "Error label should disappear when user starts correcting credentials")
    }
}
