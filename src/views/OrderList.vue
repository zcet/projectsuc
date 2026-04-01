<template>
  <div class="order-wrapper">
    <div class="card-box">
      <header class="header-section">
        <h2 class="title">🧾 รายการคำสั่งซื้อ</h2>
        <p class="subtitle">จัดการและตรวจสอบประวัติการสั่งอาหารทั้งหมด</p>
      </header>

      <div class="search-container">
        <div class="row g-3">
          <div class="col-md-4">
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-filter"></i></span>
              <select v-model="searchBy" class="form-select border-start-0">
                <option value="table_no">🔎 ค้นหาตามโต๊ะ</option>
                <option value="order_id">🧾 ค้นหาตามรหัสออเดอร์</option>
              </select>
            </div>
          </div>
          <div class="col-md-8">
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input
                type="text"
                class="form-control border-start-0"
                :placeholder="searchBy === 'table_no' ? 'ระบุหมายเลขโต๊ะ เช่น 05...' : 'ระบุรหัสออเดอร์...'"
                v-model="searchText"
              />
            </div>
          </div>
        </div>
      </div>

      <div v-if="loading" class="loading-state">
        <div class="spinner-border text-primary" role="status"></div>
        <p class="mt-2">กำลังดึงข้อมูลออเดอร์...</p>
      </div>

      <div v-else-if="error" class="alert alert-danger border-0 shadow-sm text-center">
        ⚠️ เกิดข้อผิดพลาด: {{ error }}
      </div>

      <div v-else-if="paginatedOrders.length" class="table-responsive">
        <table class="minimal-table">
          <thead>
            <tr>
              <th>รหัสออเดอร์</th>
              <th>โต๊ะ</th>
              <th>ยอดรวม (บาท)</th>
              <th>วัน-เวลา</th>
              <th>สถานะ</th>
              <th>จัดการ</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="(order, index) in paginatedOrders" :key="order.order_id" class="fade-in">
              <td class="fw-bold text-secondary">#{{ order.order_id }}</td>
              <td>
                <span class="table-badge">{{ order.table_no }}</span>
              </td>
              <td class="money">{{ order.total_amount.toLocaleString(undefined, { minimumFractionDigits: 2 }) }}</td>
              <td class="text-muted small">{{ order.order_date }}</td>
              <td>
                <span :class="['status-pill', getStatusClass(order.status)]">
                  {{ order.status }}
                </span>
              </td>
              <td>
                <button class="btn-detail" @click="showDetails(order)">
                  <i class="bi bi-eye"></i> รายละเอียด
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <div v-else class="empty-state">
        <div class="empty-icon">📂</div>
        <h4>ไม่พบข้อมูล</h4>
        <p>ลองเปลี่ยนคำค้นหาหรือตัวกรองดูอีกครั้ง</p>
      </div>

      <footer v-if="orderSummaries.length > 0" class="pagination-footer">
        <div class="entries-info">
          แสดง
          <select v-model.number="rowsPerPage" class="form-select form-select-sm d-inline-block w-auto mx-2">
            <option v-for="n in [5, 10, 20, 50]" :key="n" :value="n">{{ n }}</option>
          </select>
          จากทั้งหมด {{ orderSummaries.length }} รายการ
        </div>

        <nav class="pagination-controls">
          <button class="btn-page" @click="prevPage" :disabled="currentPage === 1">
            <i class="bi bi-chevron-left"></i>
          </button>
          <span class="page-number">หน้า <strong>{{ currentPage }}</strong> จาก {{ totalPages }}</span>
          <button class="btn-page" @click="nextPage" :disabled="currentPage === totalPages">
            <i class="bi bi-chevron-right"></i>
          </button>
        </nav>
      </footer>

      <Transition name="fade">
        <div v-if="selectedOrder" class="modal-overlay" @click.self="selectedOrder = null">
          <div class="modal-content-custom shadow-lg">
            <div class="modal-header-custom">
              <h5 class="m-0">
                <i class="bi bi-receipt"></i> สรุปบิล #{{ selectedOrder.order_id }}
              </h5>
              <button class="btn-close-custom" @click="selectedOrder = null">&times;</button>
            </div>

            <div class="modal-body-custom">
              <div class="order-info-grid mb-3">
                <div><span class="text-muted">โต๊ะ:</span> <strong>{{ selectedOrder.table_no }}</strong></div>
                <div class="text-end"><span class="text-muted">วันที่:</span> {{ selectedOrder.order_date }}</div>
              </div>

              <table class="order-detail-table">
                <thead>
                  <tr>
                    <th>รายการอาหาร</th>
                    <th class="text-center">จำนวน</th>
                    <th class="text-end">ราคา</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="item in selectedOrder.items" :key="item.product_id">
                    <td class="food-name">{{ item.product_name }}</td>
                    <td class="text-center">×{{ item.quantity }}</td>
                    <td class="text-end fw-bold">{{ Number(item.price).toFixed(2) }}</td>
                  </tr>
                </tbody>
              </table>

              <div class="bill-total-section">
                <div class="d-flex justify-content-between align-items-center">
                  <span class="total-label">ยอดรวมสุทธิ</span>
                  <span class="total-value">{{ selectedOrder.total_amount.toFixed(2) }} ฿</span>
                </div>
              </div>

              <button class="btn-close-popup" @click="selectedOrder = null">ปิดหน้าต่าง</button>
            </div>
          </div>
        </div>
      </Transition>
    </div>
  </div>
</template>

<script>
import { ref, onMounted, computed, watch } from "vue";

export default {
  setup() {
    const orders = ref([]);
    const loading = ref(true);
    const error = ref(null);
    const searchText = ref("");
    const searchBy = ref("table_no");
    const selectedOrder = ref(null);
    const currentPage = ref(1);
    const rowsPerPage = ref(10);

    const fetchOrders = async () => {
      loading.value = true;
      try {
        const res = await fetch("http://localhost/foodposvue/php_api/order_bill.php");
        const data = await res.json();
        if (data.success) {
          orders.value = data.data.map(o => ({
            ...o,
            subtotal: Number(o.subtotal),
            price: Number(o.price)
          }));
        }
      } catch (err) {
        error.value = "ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ได้";
      } finally {
        loading.value = false;
      }
    };

    onMounted(fetchOrders);

    const filteredOrders = computed(() => {
      if (!searchText.value) return orders.value;
      const kw = searchText.value.toLowerCase();
      return orders.value.filter(o => {
        if (searchBy.value === "table_no") return o.table_no.toString().includes(kw);
        if (searchBy.value === "order_id") return o.order_id.toString().includes(kw);
        return false;
      });
    });

    const orderSummaries = computed(() => {
      const summary = {};
      filteredOrders.value.forEach(o => {
        if (!summary[o.order_id]) {
          summary[o.order_id] = {
            order_id: o.order_id,
            table_no: o.table_no,
            items: [],
            total_amount: 0,
            status: o.status,
            order_date: o.order_date
          };
        }
        summary[o.order_id].items.push(o);
        summary[o.order_id].total_amount += o.subtotal;
      });
      return Object.values(summary);
    });

    const totalPages = computed(() => Math.ceil(orderSummaries.value.length / rowsPerPage.value) || 1);

    const paginatedOrders = computed(() => {
      const start = (currentPage.value - 1) * rowsPerPage.value;
      return orderSummaries.value.slice(start, start + rowsPerPage.value);
    });

    watch([rowsPerPage, searchText], () => { currentPage.value = 1; });

    const nextPage = () => { if (currentPage.value < totalPages.value) currentPage.value++; };
    const prevPage = () => { if (currentPage.value > 1) currentPage.value--; };
    const showDetails = (order) => { selectedOrder.value = order; };
    const getStatusClass = (status) => {
      if (status.includes("เสร็จ")) return "status-success";
      if (status.includes("รอ")) return "status-pending";
      if (status.includes("ยกเลิก")) return "status-danger";
      return "status-secondary";
    };

    return {
      loading, error, searchText, searchBy, selectedOrder, paginatedOrders,
      orderSummaries, currentPage, rowsPerPage, totalPages, nextPage, prevPage,
      getStatusClass, showDetails
    };
  }
};
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Kanit:wght@300;400;500;600&family=Inter:wght@400;600;700&display=swap');

/* --- Page Layout --- */
.order-wrapper {
  background-color: #f4f7fe;
  min-height: 100vh;
  padding: 40px 20px;
  font-family: 'Kanit', 'Inter', sans-serif;
  color: #2d3748;
}

.card-box {
  background: white;
  width: 100%;
  max-width: 1100px;
  margin: 0 auto;
  padding: 40px;
  border-radius: 24px;
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.04);
}

/* --- Header --- */
.header-section {
  margin-bottom: 30px;
  text-align: left;
}

.title {
  font-size: 28px;
  font-weight: 600;
  color: #1a202c;
  margin: 0;
}

.subtitle {
  color: #a0aec0;
  font-size: 15px;
}

/* --- Search & Form --- */
.search-container {
  background: #f8fafc;
  padding: 20px;
  border-radius: 16px;
  margin-bottom: 25px;
  border: 1px solid #edf2f7;
}

.form-select, .form-control {
  padding: 10px 15px;
  border-radius: 12px;
  border: 1px solid #e2e8f0;
  font-size: 14px;
}

.form-control:focus {
  box-shadow: 0 0 0 3px rgba(66, 153, 225, 0.15);
  border-color: #4299e1;
}

/* --- Table Design --- */
.table-responsive {
  border-radius: 12px;
}

.minimal-table {
  width: 100%;
  border-collapse: collapse;
}

.minimal-table thead th {
  background: #f8fafc;
  padding: 15px;
  font-size: 13px;
  font-weight: 600;
  color: #718096;
  text-transform: uppercase;
  text-align: center;
  border-bottom: 2px solid #edf2f7;
}

.minimal-table tbody tr {
  transition: all 0.2s;
  border-bottom: 1px solid #f7fafc;
}

.minimal-table tbody tr:hover {
  background-color: #f1f5f9;
}

.minimal-table td {
  padding: 18px 15px;
  text-align: center;
  vertical-align: middle;
}

.table-badge {
  background: #edf2f7;
  padding: 4px 12px;
  border-radius: 8px;
  font-weight: 600;
  color: #4a5568;
}

.money {
  font-weight: 700;
  color: #2d3748;
  font-size: 16px;
}

/* --- Status Badges --- */
.status-pill {
  padding: 5px 14px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 500;
}

.status-success { background: #c6f6d5; color: #22543d; }
.status-pending { background: #feebc8; color: #744210; }
.status-danger  { background: #fed7d7; color: #822727; }

/* --- Buttons --- */
.btn-detail {
  background: white;
  border: 1px solid #e2e8f0;
  padding: 6px 16px;
  border-radius: 10px;
  font-size: 13px;
  font-weight: 500;
  transition: all 0.2s;
}

.btn-detail:hover {
  background: #4299e1;
  color: white;
  border-color: #4299e1;
  transform: translateY(-1px);
}

/* --- Pagination --- */
.pagination-footer {
  margin-top: 30px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 20px;
  border-top: 1px solid #edf2f7;
}

.btn-page {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  border: 1px solid #e2e8f0;
  background: white;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  margin: 0 5px;
  transition: 0.2s;
}

.btn-page:hover:not(:disabled) {
  background: #f7fafc;
  border-color: #cbd5e0;
}

.btn-page:disabled {
  opacity: 0.4;
}

.page-number { font-size: 14px; color: #718096; }

/* --- Modal Overlay & Content --- */
.modal-overlay {
  position: fixed;
  top: 0; left: 0; width: 100%; height: 100%;
  background: rgba(26, 32, 44, 0.6);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
  backdrop-filter: blur(4px);
}

.modal-content-custom {
  background: white;
  width: 90%;
  max-width: 480px;
  border-radius: 20px;
  overflow: hidden;
  animation: slideUp 0.3s ease-out;
}

.modal-header-custom {
  background: #f8fafc;
  padding: 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-bottom: 1px solid #edf2f7;
}

.modal-body-custom { padding: 25px; }

.order-detail-table {
  width: 100%;
  margin: 15px 0;
}

.order-detail-table th {
  font-size: 12px;
  color: #a0aec0;
  border-bottom: 1px solid #edf2f7;
  padding-bottom: 10px;
}

.order-detail-table td { padding: 12px 0; font-size: 14px; }

.bill-total-section {
  background: #f1f6ff;
  padding: 20px;
  border-radius: 14px;
  margin: 20px 0;
}

.total-label { font-size: 14px; color: #4a5568; }
.total-value { font-size: 24px; font-weight: 700; color: #2b6cb0; }

.btn-close-popup {
  width: 100%;
  padding: 12px;
  border-radius: 12px;
  border: none;
  background: #2d3748;
  color: white;
  font-weight: 500;
}

.btn-close-custom {
  background: none; border: none; font-size: 24px; color: #a0aec0;
}

/* --- Animations --- */
@keyframes slideUp {
  from { transform: translateY(20px); opacity: 0; }
  to { transform: translateY(0); opacity: 1; }
}

.fade-in {
  animation: fadeIn 0.4s ease-in-out;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}
</style>