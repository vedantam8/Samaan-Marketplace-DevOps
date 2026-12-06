const registerForm = document.getElementById("registerForm");
const submitBtn = document.getElementById("submitBtn");
const formMessage = document.getElementById("formMessage");

registerForm.addEventListener("submit", async (event) => {
    event.preventDefault();

    const fullName = document.getElementById("full_name").value.trim();
    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value;

    submitBtn.disabled = true;
    submitBtn.textContent = "Creating account...";
    formMessage.textContent = "";

    try {
        const response = await fetch("/api/auth/register", {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify({
                full_name: fullName,
                email: email,
                password: password
            })
        });

        const data = await response.json();

        if (!response.ok) {
            const errorMessage = Array.isArray(data.detail)
                ? data.detail.map(error => error.msg).join(", ")
                : (data.detail || "Registration failed.");

            throw new Error(errorMessage);
        }

        formMessage.textContent = "Account created successfully!";
        registerForm.reset();

    } catch (error) {
        formMessage.textContent = error.message || "Something went wrong.";
    } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = "Create Account";
    }
});
