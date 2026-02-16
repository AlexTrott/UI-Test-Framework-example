// TestDataBuilder.kt
// Testing Support Module - Test Data Builders

package com.enterprise.testing.support

/**
 * Immutable test user data.
 */
data class TestUser(
    val username: String,
    val password: String,
    val displayName: String
)

/**
 * Builder for user credentials used in login tests.
 *
 * Usage:
 *   val user = UserBuilder().withUsername("admin").withPassword("secret").build()
 */
class UserBuilder {
    private var username: String = "testuser@example.com"
    private var password: String = "Test1234!"
    private var displayName: String = "Test User"

    fun withUsername(username: String) = apply { this.username = username }
    fun withPassword(password: String) = apply { this.password = password }
    fun withDisplayName(name: String) = apply { this.displayName = name }

    fun build(): TestUser = TestUser(username, password, displayName)

    companion object {
        /** A valid user that can log in successfully. */
        fun validUser(): TestUser = UserBuilder()
            .withUsername("valid.user@example.com")
            .withPassword("ValidPass123!")
            .withDisplayName("Valid User")
            .build()

        /** A user with invalid credentials (wrong password). */
        fun invalidUser(): TestUser = UserBuilder()
            .withUsername("valid.user@example.com")
            .withPassword("WrongPassword")
            .withDisplayName("Valid User")
            .build()

        /** A locked-out user account. */
        fun lockedUser(): TestUser = UserBuilder()
            .withUsername("locked.user@example.com")
            .withPassword("LockedPass123!")
            .withDisplayName("Locked User")
            .build()
    }
}
