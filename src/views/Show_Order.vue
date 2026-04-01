<template>
  <div class="order-wrapper">
    <div class="card-box shadow-sm">
      <header class="table-header">
        <div class="header-info">
          <h2 class="title">📋 รายการออเดอร์ล่าสุด</h2>
          <span class="live-indicator">
            <span class="dot"></span> Real-time Update
          </span>
        </div>
      </header>

      <div class="table-responsive">
        <table class="order-table">
          <thead>
            <tr>
              <th>รหัสออเดอร์</th>
              <th>โต๊ะ</th>
              <th>จำนวน</th>
              <th>ยอดรวม</th>
              <th>สถานะ</th>
              <th>เวลาที่สั่ง</th>
              <th>จัดการ</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="order in latestOrders" :key="order.order_id" class="order-row">
              <td class="order-id">#{{ order.order_id }}</td>
              <td>
                <span class="table-no">โต๊ะ {{ order.table_no }}</span>
              </td>
              <td>
                <span class="items-count">{{ order.items.length }} รายการ</span>
              </td>
              <td class="money">{{ Number(order.total).toLocaleString() }} ฿</td>
              <td>
                <span :class="['status-pill', getStatusClass(order.status)]">
                  {{ order.status }}
                </span>
              </td>
              <td class="time-stamp">{{ order.order_date }}</td>
              <td>
                <button class="btn-view" @click="openPopup(order)">
                  ตรวจสอบ
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <Transition name="scale">
      <div v-if="selectedOrder" class="modal-overlay" @click.self="selectedOrder = null">
        <div class="modal-card">
          <div class="modal-header">
            <h3>📦 รายละเอียดออเดอร์</h3>
            <span class="modal-table-label">โต๊ะ {{ selectedOrder.table_no }}</span>
          </div>

          <div class="modal-body">
            <table class="detail-table">
              <thead>
                <tr>
                  <th>เมนู</th>
                  <th class="text-center">จำนวน</th>
                  <th class="text-right">รวม</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="item in selectedOrder.items" :key="item.product_id">
                  <td class="food-name">{{ item.product_name }}</td>
                  <td class="text-center">x{{ item.quantity }}</td>
                  <td class="text-right">{{ Number(item.subtotal).toFixed(2) }}</td>
                </tr>
              </tbody>
            </table>

            <div class="summary-section">
              <div class="total-row">
                <span>ยอดรวมสุทธิ</span>
                <span class="total-amount">{{ Number(selectedOrder.total).toLocaleString() }} บาท</span>
              </div>
            </div>

            <div class="action-section">
              <div class="status-selector">
                <label>อัปเดตสถานะ</label>
                <select 
                  class="modern-select" 
                  v-model="orderStatus" 
                  @change="updateAllStatus(selectedOrder, orderStatus)"
                >
                  <option value="รอดำเนินการ">🟡 รอดำเนินการ</option>
                  <option value="เสร็จแล้ว">🟢 เสร็จแล้ว</option>
                  <option value="ยกเลิก">🔴 ยกเลิก</option>
                </select>
              </div>

              <div class="button-group">
                <button 
                  v-if="orderStatus === 'ยกเลิก'" 
                  class="btn-delete" 
                  @click="deleteOrder(selectedOrder)"
                >
                  🗑 ลบออเดอร์นี้
                </button>
                <button class="btn-close" @click="selectedOrder = null">ปิดหน้าต่าง</button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </Transition>
  </div>
</template>

<script>
import { ref, computed, onMounted, onUnmounted } from "vue"
import Swal from "sweetalert2"

export default {
  setup() {
    const orders = ref([])
    const selectedOrder = ref(null)
    const orderStatus = ref("รอดำเนินการ")
    let pollTimer = null

    const fetchOrders = async () => {
      try {
        const res = await fetch("http://127.0.0.1/foodposvue/php_api/show_orders.php")
        const data = await res.json()
        if (data.success) {
          orders.value = data.data
        }
      } catch (e) {
        console.error("Fetch Error:", e)
      }
    }

    onMounted(() => {
      fetchOrders()
      pollTimer = setInterval(fetchOrders, 3000)
    })

    onUnmounted(() => {
      if (pollTimer) clearInterval(pollTimer)
    })

    const groupedOrders = computed(() => {
      const map = {}
      orders.value.forEach(o => {
        if (!map[o.order_id]) {
          map[o.order_id] = {
            order_id: o.order_id,
            table_no: o.table_no,
            order_date: o.order_date,
            items: [],
            total: 0,
            status: o.status
          }
        }
        map[o.order_id].items.push(o)
        map[o.order_id].total += Number(o.subtotal)
      })
      return Object.values(map).sort((a, b) => b.order_id - a.order_id)
    })

    const latestOrders = computed(() => groupedOrders.value.slice(0, 10))

    const openPopup = (order) => {
      selectedOrder.value = order
      orderStatus.value = order.status || "รอดำเนินการ"
    }

    const updateAllStatus = async (order, status) => {
      try {
        for (const item of order.items) {
          await fetch("http://127.0.0.1/foodposvue/php_api/show_orders.php", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({
              order_id: order.order_id,
              product_id: item.product_id,
              status: status
            })
          })
        }
        fetchOrders()
      } catch (e) {
        console.error(e)
      }
    }

    const deleteOrder = async (order) => {
      const result = await Swal.fire({
        title: "ยืนยันการลบ?",
        text: "ข้อมูลออเดอร์นี้จะถูกลบออกจากระบบอย่างถาวร",
        icon: "warning",
        showCancelButton: true,
        confirmButtonColor: "#ef4444",
        cancelButtonColor: "#64748b",
        confirmButtonText: "ใช่, ลบเลย",
        cancelButtonText: "ยกเลิก"
      })

      if (!result.isConfirmed) return

      try {
        for (const item of order.items) {
          await fetch("http://127.0.0.1/foodposvue/php_api/show_orders.php", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ order_id: order.order_id, product_id: item.product_id, delete: true })
          })
        }
        Swal.fire({ icon: "success", title: "ลบข้อมูลสำเร็จ", timer: 1500, showConfirmButton: false })
        selectedOrder.value = null
        fetchOrders()
      } catch (err) {
        Swal.fire({ icon: "error", title: "เกิดข้อผิดพลาด" })
      }
    }

    const getStatusClass = (status) => {
      if (status === 'รอดำเนินการ') return 'status-pending'
      if (status === 'เสร็จแล้ว') return 'status-success'
      if (status === 'ยกเลิก') return 'status-danger'
      return ''
    }

    return {
      latestOrders, selectedOrder, openPopup, updateAllStatus,
      orderStatus, deleteOrder, getStatusClass
    }
  }
}
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Kanit:wght@300;400;500;600&display=swap');

.order-wrapper {
  background: #f0f2f5;
  min-height: 100vh;
  padding: 40px 20px;
  font-family: 'Kanit', sans-serif;
  color: #334155;
}

.card-box {
  background: #ffffff;
  width: 100%;
  max-width: 1200px;
  margin: 0 auto;
  padding: 30px;
  border-radius: 24px;
}

/* --- Header Section --- */
.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
}

.title {
  font-size: 24px;
  font-weight: 600;
  margin: 0;
}

.live-indicator {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: #10b981;
  background: #ecfdf5;
  padding: 4px 12px;
  border-radius: 20px;
}

.dot {
  width: 8px;
  height: 8px;
  background: #10b981;
  border-radius: 50%;
  animation: pulse 1.5s infinite;
}

@keyframes pulse {
  0% { opacity: 1; transform: scale(1); }
  50% { opacity: 0.4; transform: scale(1.2); }
  100% { opacity: 1; transform: scale(1); }
}

/* --- Table Design --- */
.table-responsive { overflow-x: auto; }
.order-table { width: 100%; border-collapse: separate; border-spacing: 0 10px; }
.order-table th { padding: 15px; color: #64748b; font-weight: 500; text-align: center; font-size: 14px; }
.order-row { background: #fff; transition: 0.2s; cursor: pointer; }
.order-row td { padding: 18px 15px; text-align: center; border-top: 1px solid #f1f5f9; border-bottom: 1px solid #f1f5f9; }
.order-row td:first-child { border-left: 1px solid #f1f5f9; border-top-left-radius: 12px; border-bottom-left-radius: 12px; }
.order-row td:last-child { border-right: 1px solid #f1f5f9; border-top-right-radius: 12px; border-bottom-right-radius: 12px; }
.order-row:hover { transform: scale(1.01); box-shadow: 0 4px 12px rgba(0,0,0,0.05); }

.order-id { font-weight: 600; color: #6366f1; }
.table-no { background: #f1f5f9; padding: 4px 12px; border-radius: 8px; font-weight: 500; }
.money { font-weight: 700; color: #1e293b; }

/* --- Status Pills --- */
.status-pill { padding: 6px 14px; border-radius: 30px; font-size: 12px; font-weight: 500; min-width: 100px; display: inline-block; }
.status-pending { background: #fff7ed; color: #c2410c; border: 1px solid #ffedd5; }
.status-success { background: #f0fdf4; color: #15803d; border: 1px solid #dcfce7; }
.status-danger { background: #fef2f2; color: #b91c1c; border: 1px solid #fee2e2; }

.btn-view { background: #6366f1; color: white; border: none; padding: 8px 20px; border-radius: 10px; font-weight: 500; cursor: pointer; transition: 0.2s; }
.btn-view:hover { background: #4f46e5; }

/* --- Modal Overlay --- */
.modal-overlay { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(15, 23, 42, 0.7); backdrop-filter: blur(4px); display: flex; justify-content: center; align-items: center; z-index: 1000; padding: 20px; }
.modal-card { background: white; width: 100%; max-width: 500px; border-radius: 24px; overflow: hidden; }
.modal-header { background: #f8fafc; padding: 25px; display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #edf2f7; }
.modal-header h3 { margin: 0; font-size: 20px; font-weight: 600; }
.modal-table-label { background: #6366f1; color: white; padding: 4px 12px; border-radius: 8px; font-size: 14px; }

.modal-body { padding: 25px; }
.detail-table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }
.detail-table th { text-align: left; color: #94a3b8; font-size: 12px; text-transform: uppercase; padding-bottom: 10px; }
.detail-table td { padding: 12px 0; border-bottom: 1px solid #f1f5f9; font-size: 15px; }
.food-name { font-weight: 500; color: #334155; }
.text-right { text-align: right; }
.text-center { text-align: center; }

.summary-section { background: #f8fafc; padding: 15px; border-radius: 12px; margin-bottom: 20px; }
.total-row { display: flex; justify-content: space-between; align-items: center; }
.total-amount { font-size: 22px; font-weight: 700; color: #6366f1; }

.status-selector { margin-bottom: 20px; }
.status-selector label { display: block; font-size: 13px; color: #64748b; margin-bottom: 8px; }
.modern-select { width: 100%; padding: 12px; border-radius: 12px; border: 2px solid #e2e8f0; font-family: inherit; font-size: 15px; cursor: pointer; }

.button-group { display: flex; gap: 10px; }
.btn-close { flex: 1; background: #f1f5f9; border: none; padding: 12px; border-radius: 12px; color: #475569; font-weight: 600; cursor: pointer; }
.btn-delete { flex: 1; background: #fee2e2; border: none; padding: 12px; border-radius: 12px; color: #b91c1c; font-weight: 600; cursor: pointer; }

/* Transitions */
.scale-enter-active, .scale-leave-active { transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1); }
.scale-enter-from, .scale-leave-to { opacity: 0; transform: scale(0.9); }
</style>