const menuToggle = document.querySelector(".mobile-toggle");
const menuList = document.querySelector(".main-nav ul");

if (menuToggle && menuList) {
  menuToggle.addEventListener("click", () => {
    menuList.classList.toggle("active");
  });
}

const cartBadge = document.querySelector("[data-cart-count]");

function fakeCartLoad() {
  const items = JSON.parse(localStorage.getItem("lk_cart") || "[]");
  if (items.length === 0) {
    const sample = [
      { code: "MaSP 1", name: "Arduino Uno R3", price: 150000, qty: 1 },
      { code: "MaSP 7", name: "Cảm biến nhiệt độ DS18B20", price: 35000, qty: 1 },
    ];
    localStorage.setItem("lk_cart", JSON.stringify(sample));
  }
  const cartItems = JSON.parse(localStorage.getItem("lk_cart") || "[]");
  if (cartBadge) {
    cartBadge.textContent = cartItems.length;
  }
}

fakeCartLoad();

const cartList = document.querySelector(".cart-list");
const cartTotal = document.querySelectorAll("[data-cart-total]");

if (cartList) {
  const cartItems = JSON.parse(localStorage.getItem("lk_cart") || "[]");
  cartList.innerHTML = cartItems
    .map(
      (item) => `
        <tr>
          <td>${item.code}</td>
          <td>${item.name}</td>
          <td>${item.qty}</td>
          <td>${item.price.toLocaleString("vi-VN")}₫</td>
          <td>${(item.price * item.qty).toLocaleString("vi-VN")}₫</td>
        </tr>
      `
    )
    .join("");
  const total = cartItems.reduce((sum, i) => sum + i.price * i.qty, 0);
  if (cartTotal.length) {
    cartTotal.forEach((node) => {
      node.textContent = `${total.toLocaleString("vi-VN")}₫`;
    });
  }
}

