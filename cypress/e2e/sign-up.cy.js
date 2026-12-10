describe("Sign up and login", () => {
  it("creates a new customer account (happy path)", () => {
    const email = `test-${Date.now()}@example.com`;

    cy.visit("/users/sign_up");
    cy.get("#user_email").type(email);
    cy.get("#user_password").type("password123");
    cy.get("#user_password_confirmation").type("password123");
    cy.get("input[type=submit]").click();

    cy.contains("signed up successfully").should("be.visible");
  });

  it("shows an error when passwords do not match (unhappy path)", () => {
    const email = `test-${Date.now()}@example.com`;

    cy.visit("/users/sign_up");
    cy.get("#user_email").type(email);
    cy.get("#user_password").type("password123");
    cy.get("#user_password_confirmation").type("different456");
    cy.get("input[type=submit]").click();

    cy.contains("doesn't match").should("be.visible");
    cy.url().should("include", "/users");
  });

  it("shows an error when login password is wrong (unhappy path)", () => {
    cy.visit("/users/sign_in");
    cy.get("#user_email").type("nobody-here@example.com");
    cy.get("#user_password").type("wrongpassword");
    cy.get("input[type=submit]").click();

    cy.contains(".alert", /invalid email or password/i).should("be.visible");
  });
});