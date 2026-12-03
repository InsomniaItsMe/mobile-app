const supabaseUrl = "https://peqatqvzbrpflgmnnhty.supabase.co";
const supabaseKey = "sb_publishable_cqM6QbN-U0nnVzvgP4O81w_KC0UI-GA";

const db = window.supabase.createClient(supabaseUrl, supabaseKey);

const form = document.getElementById("registerForm");
const message = document.getElementById("message");

// Добавление пользователя (INSERT)
form.addEventListener("submit", async (event) => {
    event.preventDefault();

    const name = document.getElementById("name").value;
    const email = document.getElementById("email").value;

    const { error } = await db
        .from("users")
        .insert([{ name, email }]);

    if (error) {
        message.textContent = "Ошибка: " + error.message;
    } else {
        message.textContent = "Пользователь добавлен!";
        form.reset();
        loadUsers();
    }
});

// Получение пользователей (SELECT)
async function loadUsers() {
    const { data, error } = await db
        .from("users")
        .select("*");

    if (error) {
        message.textContent = error.message;
        return;
    }

    const list = document.getElementById("users");
    list.innerHTML = "";

    data.forEach(user => {
        const li = document.createElement("li");
        li.textContent = user.name + " — " + user.email;
        list.appendChild(li);
    });
}

document.getElementById("loadUsers")
    .addEventListener("click", loadUsers);

loadUsers();
