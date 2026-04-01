<template>
  <div class="admin-wrapper">
    <div class="main-card">
      <header class="d-flex justify-content-between align-items-center mb-4">
        <div>
          <h2 class="fw-bold m-0">📦 จัดการคลังสินค้า</h2>
          <p class="text-muted small">เพิ่ม แก้ไข หรือลบรายการอาหารในระบบ</p>
        </div>
        <button class="btn-add-product" @click="openAddModal">
          <i class="bi bi-plus-lg"></i> เพิ่มสินค้าใหม่
        </button>
      </header>

      <div class="filter-bar">
        <div class="row g-3">
          <div class="col-md-4">
            <div class="input-group">
              <span class="input-group-text bg-white border-end-0"><i class="bi bi-funnel"></i></span>
              <select v-model="selectedCategory" class="form-select border-start-0">
                <option value="">ทุกประเภทสินค้า</option>
                <option v-for="cat in categories" :key="cat.category_id" :value="cat.category_name">
                  {{ cat.category_name }}
                </option>
              </select>
            </div>
          </div>
          <div class="col-md-2 ms-auto">
            <select v-model.number="itemsPerPage" class="form-select">
              <option :value="5">แสดง 5 แถว</option>
              <option :value="10">แสดง 10 แถว</option>
              <option :value="20">แสดง 20 แถว</option>
            </select>
          </div>
        </div>
      </div>

      <div class="table-responsive mt-3">
        <table class="custom-table">
          <thead>
            <tr>
              <th width="80">ID</th>
              <th width="100">รูปภาพ</th>
              <th>ชื่อสินค้า</th>
              <th>ราคา (บาท)</th>
              <th width="120">จัดการ</th>
            </tr>
          </thead>
          <tbody v-if="!loading">
            <tr v-for="product in paginatedProducts" :key="product.product_id" class="align-middle">
              <td class="text-muted fw-bold">#{{ product.product_id }}</td>
              <td>
                <div class="img-wrapper">
                  <img v-if="product.image" :src="'http://localhost/foodposvue/php_api/uploads/' + product.image" class="img-fluid rounded shadow-sm">
                  <div v-else class="no-img">N/A</div>
                </div>
              </td>
              <td>
                <div class="fw-bold">{{ product.product_name }}</div>
                <div class="text-primary small">{{ product.category_name }}</div>
              </td>
              <td>
                <span class="price-pill">{{ Number(product.price).toLocaleString() }} ฿</span>
              </td>
              <td>
                <div class="d-flex gap-2 justify-content-center">
                  <button class="btn-action edit" @click="openEditModal(product)"><i class="bi bi-pencil-square"></i></button>
                  <button class="btn-action delete" @click="deleteProduct(product.product_id)"><i class="bi bi-trash3"></i></button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>

        <div v-if="loading" class="text-center py-5">
          <div class="spinner-border text-primary" role="status"></div>
          <p class="mt-2 text-muted">กำลังโหลดข้อมูล...</p>
        </div>
      </div>

      <nav v-if="totalPages > 1" class="mt-4">
        <ul class="pagination justify-content-center">
          <li class="page-item" :class="{ disabled: currentPage === 1 }">
            <button class="page-link" @click="prevPage">ก่อนหน้า</button>
          </li>
          <li class="page-item" v-for="page in totalPages" :key="page" :class="{ active: currentPage === page }">
            <button class="page-link" @click="goToPage(page)">{{ page }}</button>
          </li>
          <li class="page-item" :class="{ disabled: currentPage === totalPages }">
            <button class="page-link" @click="nextPage">ถัดไป</button>
          </li>
        </ul>
      </nav>
    </div>

    <div class="modal fade" id="productModal" tabindex="-1" ref="modalElement">
      <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
          <div class="modal-header">
            <h5 class="fw-bold m-0">{{ isEditMode ? '✏️ แก้ไขข้อมูลสินค้า' : '✨ เพิ่มสินค้าใหม่' }}</h5>
            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
          </div>
          <div class="modal-body p-4">
            <form @submit.prevent="saveProduct">
              <div class="mb-3">
                <label class="form-label fw-bold">ชื่อสินค้า</label>
                <input v-model="editForm.product_name" type="text" class="form-control custom-input" placeholder="ตัวอย่าง: ข้าวกะเพราไก่" required>
              </div>
              <div class="mb-3">
                <label class="form-label fw-bold">ประเภทสินค้า</label>
                <select v-model="editForm.category_id" class="form-select custom-input" required>
                  <option value="" disabled>กรุณาเลือกประเภท</option>
                  <option v-for="cat in categories" :key="cat.category_id" :value="cat.category_id">{{ cat.category_name }}</option>
                </select>
              </div>
              <div class="row">
                <div class="col-md-6 mb-3">
                  <label class="form-label fw-bold">ราคา (บาท)</label>
                  <input v-model.number="editForm.price" type="number" class="form-control custom-input" placeholder="0" required>
                </div>
                <div class="col-md-6 mb-3">
                  <label class="form-label fw-bold">สต็อกสินค้า</label>
                  <input v-model.number="editForm.stock" type="number" class="form-control custom-input" placeholder="0" required>
                </div>
              </div>
              <div class="mb-3">
                <label class="form-label fw-bold">รูปภาพสินค้า</label>
                <input type="file" @change="handleFileUpload" class="form-control custom-input">
                <div v-if="editForm.image && isEditMode" class="mt-3">
                  <p class="small text-muted mb-1">รูปปัจจุบัน:</p>
                  <img :src="'http://localhost/foodposvue/php_api/uploads/' + editForm.image" class="img-preview rounded">
                </div>
              </div>
              <button type="submit" class="btn-save-submit w-100 mt-3">
                {{ isEditMode ? 'ยืนยันการแก้ไข' : 'บันทึกข้อมูลสินค้า' }}
              </button>
            </form>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted, watch } from "vue";

export default {
  setup() {
    const products = ref([]);
    const categories = ref([]);
    const selectedCategory = ref("");
    const loading = ref(true);
    const error = ref(null);
    const isEditMode = ref(false);
    
    // กำหนด Initial State ให้ครบถ้วนเพื่อป้องกัน Error undefined
    const editForm = ref({
      product_id: null,
      product_name: "",
      price: 0,
      stock: 0,
      image: "",
      category_id: ""
    });

    const newImageFile = ref(null);
    let modalInstance = null;

    const currentPage = ref(1);
    const itemsPerPage = ref(10);

    const fetchProducts = async () => {
      loading.value = true;
      try {
        const res = await fetch("http://localhost/foodposvue/php_api/api_product.php");
        const data = await res.json();
        if (data.success) {
          products.value = data.data;
          categories.value = data.categories;
        }
      } catch (err) {
        error.value = "โหลดข้อมูลไม่สำเร็จ";
      } finally {
        loading.value = false;
      }
    };

    const openAddModal = () => {
      isEditMode.value = false;
      editForm.value = { product_id: null, product_name: "", price: 0, stock: 0, image: "", category_id: "" };
      newImageFile.value = null;
      showBsModal();
    };

    const openEditModal = (product) => {
      isEditMode.value = true;
      editForm.value = { ...product }; // Copy ข้อมูลใส่ Form
      newImageFile.value = null;
      showBsModal();
    };

    const showBsModal = () => {
      if (!modalInstance) {
        modalInstance = new window.bootstrap.Modal(document.getElementById("productModal"));
      }
      modalInstance.show();
    };

    const saveProduct = async () => {
      const formData = new FormData();
      formData.append("action", isEditMode.value ? "update" : "add");
      if (isEditMode.value) formData.append("product_id", editForm.value.product_id);
      
      formData.append("product_name", editForm.value.product_name);
      formData.append("price", editForm.value.price);
      formData.append("stock", editForm.value.stock);
      formData.append("category_id", editForm.value.category_id);
      if (newImageFile.value) formData.append("image", newImageFile.value);

      try {
        const res = await fetch("http://localhost/foodposvue/php_api/api_product.php", {
          method: "POST",
          body: formData
        });
        const result = await res.json();
        if (result.success) {
          fetchProducts();
          modalInstance.hide();
        }
      } catch (err) {
        alert("บันทึกไม่สำเร็จ");
      }
    };

    const deleteProduct = async (id) => {
      if (!confirm("⚠️ ยืนยันการลบสินค้านี้?")) return;
      const formData = new FormData();
      formData.append("action", "delete");
      formData.append("product_id", id);

      await fetch("http://localhost/foodposvue/php_api/api_product.php", { method: "POST", body: formData });
      fetchProducts();
    };

    // Pagination & Filter Logic
    const filteredProducts = computed(() => {
      if (!selectedCategory.value) return products.value;
      return products.value.filter(p => p.category_name === selectedCategory.value);
    });

    const totalPages = computed(() => Math.ceil(filteredProducts.value.length / itemsPerPage.value) || 1);

    const paginatedProducts = computed(() => {
      const start = (currentPage.value - 1) * itemsPerPage.value;
      return filteredProducts.value.slice(start, start + itemsPerPage.value);
    });

    const handleFileUpload = (e) => { newImageFile.value = e.target.files[0]; };
    const goToPage = (p) => { currentPage.value = p; };
    const prevPage = () => { if (currentPage.value > 1) currentPage.value--; };
    const nextPage = () => { if (currentPage.value < totalPages.value) currentPage.value++; };

    watch(itemsPerPage, () => { currentPage.value = 1; });
    onMounted(fetchProducts);

    return {
      products, categories, selectedCategory, loading, isEditMode, editForm,
      openAddModal, openEditModal, saveProduct, deleteProduct, handleFileUpload,
      paginatedProducts, totalPages, currentPage, itemsPerPage,
      goToPage, prevPage, nextPage
    };
  }
};
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Kanit:wght@300;400;500;600&display=swap');

.admin-wrapper {
  font-family: 'Kanit', sans-serif;
  background-color: #f8f9fa;
  min-height: 100vh;
  padding: 3rem 1rem;
}

.main-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 10px 30px rgba(0,0,0,0.05);
  padding: 2.5rem;
  max-width: 1100px;
  margin: 0 auto;
}

.btn-add-product {
  background: #0d6efd;
  color: white;
  border: none;
  padding: 10px 24px;
  border-radius: 12px;
  font-weight: 500;
  transition: 0.3s;
}

.btn-add-product:hover {
  background: #0b5ed7;
  transform: translateY(-2px);
  box-shadow: 0 5px 15px rgba(13, 110, 253, 0.3);
}

.filter-bar {
  background: #f1f3f5;
  padding: 1rem;
  border-radius: 15px;
  margin-bottom: 1.5rem;
}

.custom-table {
  width: 100%;
  border-collapse: separate;
  border-spacing: 0 12px;
}

.custom-table th {
  background: transparent;
  color: #adb5bd;
  font-weight: 500;
  text-transform: uppercase;
  font-size: 13px;
  border: none;
  padding: 10px 20px;
  text-align: center;
}

.custom-table tbody tr {
  background: #fff;
  transition: 0.2s;
  box-shadow: 0 2px 5px rgba(0,0,0,0.02);
}

.custom-table tbody tr:hover {
  background: #f8f9ff;
  transform: scale(1.01);
}

.custom-table td {
  padding: 15px 20px;
  border-top: 1px solid #f1f3f5;
  border-bottom: 1px solid #f1f3f5;
  text-align: center;
}

.custom-table td:first-child { border-left: 1px solid #f1f3f5; border-radius: 12px 0 0 12px; }
.custom-table td:last-child { border-right: 1px solid #f1f3f5; border-radius: 0 12px 12px 0; }

.img-wrapper {
  width: 60px;
  height: 60px;
  margin: 0 auto;
}

.no-img {
  width: 100%; height: 100%;
  background: #e9ecef;
  display: flex; align-items: center; justify-content: center;
  border-radius: 10px; color: #adb5bd; font-size: 12px;
}

.price-pill {
  background: #e7f5ff;
  color: #228be6;
  font-weight: 600;
  padding: 5px 15px;
  border-radius: 20px;
}

.btn-action {
  width: 38px; height: 38px;
  border-radius: 10px;
  border: none;
  display: flex; align-items: center; justify-content: center;
  transition: 0.2s;
}

.btn-action.edit { background: #fff4e6; color: #fd7e14; }
.btn-action.edit:hover { background: #fd7e14; color: #fff; }

.btn-action.delete { background: #fff5f5; color: #fa5252; }
.btn-action.delete:hover { background: #fa5252; color: #fff; }

/* Form & Modal */
.custom-input {
  border-radius: 10px;
  padding: 12px;
  border: 1px solid #dee2e6;
}

.custom-input:focus {
  box-shadow: 0 0 0 4px rgba(13, 110, 253, 0.1);
}

.img-preview {
  width: 100px;
  height: 100px;
  object-fit: cover;
  border: 2px solid #f1f3f5;
}

.btn-save-submit {
  background: #0d6efd;
  color: white;
  border: none;
  padding: 14px;
  border-radius: 12px;
  font-weight: 600;
  transition: 0.2s;
}

.btn-save-submit:hover { background: #0b5ed7; }
</style>