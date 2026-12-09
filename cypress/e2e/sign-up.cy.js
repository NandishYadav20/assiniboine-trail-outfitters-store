describe("Sign up", () => {
  it("creates a new customer account", () => {
    const email = `test-${Date.now()}@example.com`;

    cy.visit("/users/sign_up");
    cy.get("#user_email").type(email);
    cy.get("#user_password").type("password123");
    cy.get("#user_password_confirmation").type("password123");
    cy.get("input[type=submit]").click();

    cy.contains("signed up successfully").should("be.visible");
  });
});
