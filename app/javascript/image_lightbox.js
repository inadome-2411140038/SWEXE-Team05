
// 画像クリックを検知
document.addEventListener("click", (event) => {
  const image = event.target.closest(".zoomable-image");
  const lightbox = document.getElementById("image-lightbox");
  const lightboxImage = document.getElementById("lightbox-image");

  if (image && lightbox && lightboxImage) {
    lightboxImage.src = image.src;
    lightboxImage.alt = image.alt;
    lightbox.classList.add("active");
    document.body.style.overflow = "hidden";
    return;
  }

  // ×ボタンまたは背景をクリックしたとき
  if (
    event.target.closest(".lightbox-close") ||
    event.target.id === "image-lightbox"
  ) {
    closeLightbox();
  }
});

// 画像を閉じる
function closeLightbox() {
  const lightbox = document.getElementById("image-lightbox");
  const lightboxImage = document.getElementById("lightbox-image");

  if (!lightbox || !lightboxImage) return;

  lightbox.classList.remove("active");
  lightboxImage.src = "";
  document.body.style.overflow = "";
}

// Escキーで閉じる
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    closeLightbox();
  }
});

