/* One declaration per PRBA laboratory, after oral approval by the instructor. */
(function () {
  "use strict";
  const root = document.getElementById("lab-confirmation");
  if (!root) return;
  const form = root.querySelector("form");
  const message = root.querySelector('[role="status"]');
  const button = form.querySelector("button");
  const errors = {
    invalid_email: "Wpisz poprawny e-mail.",
    email_domain_not_allowed: "Użyj adresu @wat.edu.pl lub jego subdomeny.",
    invalid_group: "Wybierz grupę 1, 2 lub 3.",
    save_unavailable: "Serwer zapisu jest niedostępny. Spróbuj ponownie."
  };
  button.disabled = false;
  form.addEventListener("submit", async function (event) {
    event.preventDefault();
    button.disabled = true;
    message.textContent = "Zapisywanie potwierdzenia…";
    try {
      const response = await fetch(root.dataset.endpoint, {
        method: "POST", credentials: "omit", cache: "no-store",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({course: "prba2026", lab: root.dataset.lab, action: "confirm",
          email: form.elements.email.value.trim().toLowerCase(), group: form.elements.group.value}),
        signal: AbortSignal.timeout(15000)
      });
      const data = await response.json();
      if (!response.ok || data.ok !== true) {
        throw new Error(errors[data.error] || "Serwer nie przyjął potwierdzenia. Zgłoś problem prowadzącemu.");
      }
      message.textContent = "Potwierdzenie zapisane. Ponowne kliknięcie nie tworzy drugiego wpisu dla tego laboratorium.";
    } catch (error) {
      message.textContent = error.name === "AbortError" || error.name === "TimeoutError"
        ? "Przekroczono czas oczekiwania. Sprawdź połączenie i spróbuj ponownie."
        : (error.message === "Failed to fetch" ? "Brak połączenia z serwerem. Spróbuj ponownie." : error.message);
    } finally {
      button.disabled = false;
    }
  });
}());
