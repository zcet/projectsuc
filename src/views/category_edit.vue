<template>
  <div class="category-wrapper">
    <div class="content-card shadow-sm">
      <header class="page-header">
        <div class="title-group">
          <h2 class="title">📂 ประเภทสินค้า</h2>
          <p class="subtitle">จัดการหมวดหมู่เมนูอาหารและเครื่องดื่ม</p>
        </div>
        <button class="add-btn-primary" @click="openAdd">
          <span class="plus-icon">+</span> เพิ่มประเภทใหม่
        </button>
      </header>

      <div class="table-container">
        <table class="modern-table">
          <thead>
            <tr>
              <th width="100">รหัส (ID)</th>
              <th>ชื่อประเภทสินค้า</th>
              <th width="180" class="text-center">จัดการ</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="c in categories" :key="c.category_id" class="table-row">
              <td class="id-cell">#{{ c.category_id }}</td>
              <td class="name-cell">{{ c.category_name }}</td>
              <td class="action-cell">
                <div class="btn-group">
                  <button class="btn-edit" @click="openEdit(c)" title="แก้ไข">
                    ✏️ แก้ไข
                  </button>
                  <button class="btn-delete" @click="remove(c.category_id)" title="ลบ">
                    🗑 ลบ
                  </button>
                </div>
              </td>
            </tr>
            <tr v-if="categories.length === 0">
              <td colspan="3" class="empty-state">ไม่พบข้อมูลประเภทสินค้า</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <transition name="fade">
      <div v-if="showModal" class="modal-overlay" @click.self="showModal = false">
        <div class="modal-content">
          <div class="modal-header">
            <h3>{{ mode == 'add' ? '✨ เพิ่มประเภทสินค้า' : '📝 แก้ไขประเภทสินค้า' }}</h3>
          </div>
          <div class="modal-body">
            <label class="input-label">ชื่อประเภทสินค้า</label>
            <input
              v-model="form.category_name"
              placeholder="เช่น อาหารจานเดียว, เครื่องดื่ม..."
              class="custom-input"
              @keyup.enter="save"
            />
          </div>
          <div class="modal-footer">
            <button class="btn-cancel" @click="showModal = false">ยกเลิก</button>
            <button class="btn-save" @click="save">บันทึกข้อมูล</button>
          </div>
        </div>
      </div>
    </transition>
  </div>
</template>

<script>
import axios from "axios"

export default {
  data() {
    return {
      categories: [],
      showModal: false,
      mode: "add",
      form: {
        category_id: "",
        category_name: ""
      }
    }
  },
  mounted() {
    this.fetch()
  },
  methods: {
    async fetch() {
      try {
        const res = await axios.get("http://127.0.0.1/foodposvue/php_api/category_api.php")
        this.categories = res.data.data
      } catch (e) {
        console.error("Fetch error:", e)
      }
    },
    openAdd() {
      this.mode = "add"
      this.form = { category_id: "", category_name: "" }
      this.showModal = true
    },
    openEdit(c) {
      this.mode = "edit"
      this.form = { ...c }
      this.showModal = true
    },
    async save() {
      if (!this.form.category_name.trim()) return alert("กรุณากรอกชื่อประเภท")
      
      let formData = new FormData()
      formData.append("action", this.mode == "add" ? "add" : "update")
      formData.append("category_id", this.form.category_id)
      formData.append("category_name", this.form.category_name)

      try {
        await axios.post("http://127.0.0.1/foodposvue/php_api/category_api.php", formData)
        this.showModal = false
        this.fetch()
      } catch (e) {
        alert("เกิดข้อผิดพลาดในการบันทึก")
      }
    },
    async remove(id) {
      if (!confirm("คุณแน่ใจหรือไม่ว่าต้องการลบประเภทนี้?")) return

      let form = new FormData()
      form.append("action", "delete")
      form.append("category_id", id)

      try {
        await axios.post("http://127.0.0.1/foodposvue/php_api/category_api.php", form)
        this.fetch()
      } catch (e) {
        alert("ไม่สามารถลบได้ เนื่องจากมีการใช้งานอยู่")
      }
    }
  }
}
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Kanit:wght@300;400;500;600&display=swap');

.category-wrapper {
  background-color: #f4f7fa;
  min-height: 100vh;
  padding: 40px 20px;
  font-family: 'Kanit', sans-serif;
  color: #334155;
}

.content-card {
  max-width: 850px;
  margin: auto;
  background: white;
  padding: 35px;
  border-radius: 24px;
  box-shadow: 0 10px 25px rgba(0,0,0,0.05);
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
}

.title {
  font-size: 24px;
  font-weight: 600;
  margin: 0;
  color: #1e293b;
}

.subtitle {
  font-size: 14px;
  color: #64748b;
  margin: 5px 0 0;
}

.add-btn-primary {
  background: #6366f1;
  color: white;
  border: none;
  padding: 10px 22px;
  border-radius: 12px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s;
  box-shadow: 0 4px 12px rgba(99, 102, 241, 0.2);
}

.add-btn-primary:hover {
  background: #4f46e5;
  transform: translateY(-2px);
  box-shadow: 0 6px 15px rgba(99, 102, 241, 0.3);
}

/* Modern Table */
.table-container {
  overflow-x: auto;
}

.modern-table {
  width: 100%;
  border-collapse: collapse;
}

.modern-table th {
  padding: 18px 15px;
  background: #f8fafc;
  color: #64748b;
  font-weight: 500;
  font-size: 14px;
  text-align: left;
  border-bottom: 2px solid #f1f5f9;
}

.table-row {
  transition: background 0.2s;
}

.table-row:hover {
  background: #fcfdfe;
}

.table-row td {
  padding: 18px 15px;
  border-bottom: 1px solid #f1f5f9;
}

.id-cell {
  font-weight: 600;
  color: #94a3b8;
}

.name-cell {
  font-weight: 500;
  color: #334155;
  font-size: 16px;
}

.action-cell {
  text-align: center;
}

.btn-group {
  display: flex;
  gap: 8px;
  justify-content: center;
}

.btn-edit, .btn-delete {
  padding: 7px 14px;
  border-radius: 8px;
  border: none;
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  transition: 0.2s;
}

.btn-edit {
  background: #eef2ff;
  color: #4f46e5;
}

.btn-edit:hover {
  background: #6366f1;
  color: white;
}

.btn-delete {
  background: #fff1f2;
  color: #e11d48;
}

.btn-delete:hover {
  background: #e11d48;
  color: white;
}

/* Modal Styling */
.modal-overlay {
  position: fixed;
  top: 0; left: 0;
  width: 100%; height: 100%;
  background: rgba(15, 23, 42, 0.6);
  backdrop-filter: blur(4px);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
}

.modal-content {
  background: white;
  padding: 35px;
  border-radius: 28px;
  width: 100%;
  max-width: 400px;
  box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
  animation: slideUp 0.3s ease-out;
}

@keyframes slideUp {
  from { transform: translateY(20px); opacity: 0; }
  to { transform: translateY(0); opacity: 1; }
}

.modal-header h3 {
  margin: 0 0 25px 0;
  font-size: 20px;
  color: #1e293b;
}

.input-label {
  display: block;
  font-size: 14px;
  margin-bottom: 8px;
  color: #64748b;
  font-weight: 500;
}

.custom-input {
  width: 100%;
  padding: 12px 16px;
  border: 2px solid #e2e8f0;
  border-radius: 12px;
  font-family: inherit;
  font-size: 15px;
  transition: all 0.2s;
  box-sizing: border-box;
}

.custom-input:focus {
  outline: none;
  border-color: #6366f1;
  box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.1);
}

.modal-footer {
  margin-top: 30px;
  display: flex;
  justify-content: flex-end;
  gap: 12px;
}

.btn-cancel {
  background: #f1f5f9;
  color: #475569;
  border: none;
  padding: 10px 20px;
  border-radius: 12px;
  font-weight: 600;
  cursor: pointer;
}

.btn-save {
  background: #6366f1;
  color: white;
  border: none;
  padding: 10px 20px;
  border-radius: 12px;
  font-weight: 600;
  cursor: pointer;
}

.empty-state {
  text-align: center;
  padding: 40px;
  color: #94a3b8;
  font-style: italic;
}

/* Transition */
.fade-enter-active, .fade-leave-active { transition: opacity 0.2s; }
.fade-enter-from, .fade-leave-to { opacity: 0; }
</style>