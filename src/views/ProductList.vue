  <template>
  <div class="pos-bg py-4">
    <div class="container-fluid">
      <div class="row g-4">
        
        <div class="col-lg-8">
          <div class="pos-card p-4">
            <div class="d-flex justify-content-between align-items-end mb-4 flex-wrap gap-3">
              <div>
                <h4 class="mb-3 fw-bold header-title">🍽️ เมนูอาหาร</h4>
                <div class="d-flex gap-2 flex-wrap">
                  <button 
                    class="btn category-btn" 
                    :class="selectedCategory === 0 ? 'btn-dark active' : 'btn-light'"
                    @click="selectedCategory = 0">
                    ทั้งหมด
                  </button>
                  <button 
                    class="btn category-btn" 
                    :class="selectedCategory === 1 ? 'btn-cat-primary active' : 'btn-light'"
                    @click="selectedCategory = 1">
                    🍜 อาหาร
                  </button>
                  <button 
                    class="btn category-btn" 
                    :class="selectedCategory === 2 ? 'btn-cat-success active' : 'btn-light'"
                    @click="selectedCategory = 2">
                    🍰 ของหวาน
                  </button>
                  <button 
                    class="btn category-btn" 
                    :class="selectedCategory === 3 ? 'btn-cat-warning active' : 'btn-light'"
                    @click="selectedCategory = 3">
                    🥤 เครื่องดื่ม
                  </button>
                </div>
              </div>

              <div class="table-selector-card">
                <label class="table-label">เลือกโต๊ะ</label>
                <select v-model="selectedTable" class="table-select-custom">
                  <option disabled value="">ระบุโต๊ะ...</option>
                  <option v-for="table in tables" :key="table" :value="table">
                    โต๊ะ {{ table }}
                  </option>
                </select>
              </div>
            </div>

            <div class="row row-cols-1 row-cols-sm-2 row-cols-md-3 row-cols-xl-4 g-3">
              <div class="col" v-for="product in filteredProducts" :key="product.product_id">
                <div class="food-card" @click="addToCart(product)">
                  <div class="food-image-wrapper">
                    <img
                      :src="'http://localhost/foodposvue/php_api/uploads/' + product.image"
                      :alt="product.product_name"
                      onerror="this.src='https://placehold.co/400x400?text=No+Image'"
                    >
                  </div>
                  <div class="food-info p-3">
                    <h6 class="text-truncate">{{ product.product_name }}</h6>
                    <p class="price-text mb-2">{{ parseFloat(product.price).toLocaleString() }} บาท</p>
                    <button class="btn btn-success btn-sm w-100">
                      สั่งรายการนี้
                    </button>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <div class="col-lg-4">
          <div class="pos-card p-4 sticky-top" style="top: 1.5rem;">
            <div class="d-flex justify-content-between align-items-center mb-3">
              <h5 class="mb-0 fw-bold">📋 รายการสั่งซื้อ</h5>
              <span class="date-badge">{{ today }}</span>
            </div>

            <div class="cart-scroll-area">
              <table class="table table-hover align-middle" v-if="cart.length">
                <thead class="table-light">
                  <tr>
                    <th>สินค้า</th>
                    <th class="text-center">จำนวน</th>
                    <th class="text-end">รวม</th>
                    <th></th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="(item, index) in cart" :key="index">
                    <td class="text-truncate" style="max-width: 120px;">{{ item.product_name }}</td>
                    <td class="text-center">
                      <span class="badge bg-light text-dark border">{{ item.quantity }}</span>
                    </td>
                    <td class="text-end">{{ (item.price * item.quantity).toFixed(2) }}</td>
                    <td class="text-end">
                      <button class="btn btn-sm btn-outline-danger border-0" @click.stop="removeFromCart(index)">
                        🗑️
                      </button>
                    </td>
                  </tr>
                </tbody>
              </table>

              <div v-else class="text-center text-muted py-5">
                <div class="display-6 mb-2">🛒</div>
                <p>ไม่มีสินค้าในตะกร้า</p>
              </div>
            </div>

            <hr>

            <div class="total-section">
              <div class="d-flex justify-content-between align-items-center mb-3">
                <span class="text-muted">โต๊ะที่สั่ง:</span>
                <span class="fw-bold text-primary">{{ selectedTable ? 'โต๊ะ ' + selectedTable : 'ยังไม่ได้ระบุ' }}</span>
              </div>
              <div class="d-flex justify-content-between align-items-center mb-4">
                <h5 class="mb-0 fw-bold">รวมทั้งสิ้น</h5>
                <h4 class="mb-0 fw-bold text-success">{{ totalPrice.toLocaleString(undefined, {minimumFractionDigits: 2}) }} บาท</h4>
              </div>

              <button
                v-if="cart.length"
                class="btn btn-danger btn-lg w-100 shadow-sm"
                @click="submitOrder">
                ยืนยันการสั่งซื้อ
              </button>
            </div>
          </div>
        </div>

      </div>
    </div>
  </div>
</template>

  <script>
  import { ref, computed, onMounted } from "vue"
  import Swal from "sweetalert2"

  export default {
    setup() {
      const products = ref([])
      const cart = ref([])
      const selectedTable = ref("")
      const selectedCategory = ref(0)
      const tables = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]
      const today = new Date().toLocaleDateString("th-TH", {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
      })

      const fetchProducts = async () => {
        try {
          const res = await fetch("http://127.0.0.1/foodposvue/php_api/show_product.php")
          const result = await res.json()
          if (result.success) {
            products.value = result.data
          }
        } catch (error) {
          console.error("Fetch Error:", error)
        }
      }

      const filteredProducts = computed(() => {
        if (selectedCategory.value === 0) return products.value
        return products.value.filter(p => p.category_id == selectedCategory.value)
      })

      const addToCart = (product) => {
        if (!selectedTable.value) {
          Swal.fire({
            icon: "warning",
            title: "ลืมเลือกโต๊ะหรือเปล่า?",
            text: "กรุณาเลือกโต๊ะก่อนเริ่มสั่งอาหารนะครับ",
            confirmButtonColor: '#0d6efd'
          })
          return
        }

        const existing = cart.value.find(item => item.product_id === product.product_id)

        if (existing) {
          existing.quantity++
        } else {
          cart.value.push({
            product_id: product.product_id,
            product_name: product.product_name,
            price: parseFloat(product.price),
            quantity: 1
          })
        }

        const Toast = Swal.mixin({
          toast: true,
          position: 'top-end',
          showConfirmButton: false,
          timer: 1000,
          timerProgressBar: true
        })
        Toast.fire({
          icon: 'success',
          title: `เพิ่ม ${product.product_name} แล้ว`
        })
      }

      const removeFromCart = (index) => {
        cart.value.splice(index, 1)
      }

      const totalPrice = computed(() => {
        return cart.value.reduce((sum, item) => sum + item.price * item.quantity, 0)
      })

      const submitOrder = async () => {
        if (!selectedTable.value || !cart.value.length) return

        const confirm = await Swal.fire({
          title: "ยืนยันออเดอร์?",
          text: `ส่งรายการอาหารไปที่โต๊ะ ${selectedTable.value}`,
          icon: "question",
          showCancelButton: true,
          confirmButtonText: "ยืนยัน",
          cancelButtonText: "ตรวจสอบอีกครั้ง",
          confirmButtonColor: '#198754'
        })

        if (!confirm.isConfirmed) return

        const orderData = {
          table_no: selectedTable.value,
          items: cart.value,
          total: totalPrice.value
        }

        try {
          const response = await fetch("http://127.0.0.1/foodposvue/php_api/create_order.php", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(orderData)
          })

          const result = await response.json()

          if (result.success) {
            cart.value = []
            Swal.fire({
              icon: "success",
              title: "สั่งอาหารเรียบร้อย!",
              text: "รายการของคุณถูกส่งไปยังห้องครัวแล้ว",
              timer: 2000,
              showConfirmButton: false
            })
          } else {
            Swal.fire({ icon: "error", title: "เกิดข้อผิดพลาด", text: result.message })
          }
        } catch (err) {
          Swal.fire({ icon: "error", title: "ติดต่อ Server ไม่ได้" })
        }
      }

      onMounted(fetchProducts)

      return {
        products, filteredProducts, selectedCategory, cart,
        selectedTable, tables, today, addToCart, removeFromCart,
        submitOrder, totalPrice
      }
    }
  }
  </script>
<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Sarabun:wght@300;400;600;700&display=swap');

.pos-bg {
  background: #f8f9fa;
  min-height: 100vh;
  font-family: 'Sarabun', sans-serif;
}

.pos-card {
  background: #ffffff;
  border-radius: 20px;
  border: none;
  box-shadow: 0 4px 20px rgba(0,0,0,0.03);
}

.header-title {
  color: #3d3d3d;
  font-size: 1.6rem;
}

/* --- Category Buttons Custom --- */
.category-btn {
  padding: 10px 22px;
  border-radius: 15px;
  font-weight: 600;
  transition: all 0.3s ease;
  border: none;
  background-color: #ffffff;
  color: #7f8c8d;
  box-shadow: 0 2px 8px rgba(0,0,0,0.04);
}

.category-btn.btn-light:hover {
  background-color: #f1f2f6;
  color: #2d3436;
}

/* Colors for Active States (ตามรูปที่คุณต้องการ) */
.btn-cat-primary.active { background-color: #f0f7ff !important; color: #0d6efd !important; border: 1px solid #cfe2ff !important; }
.btn-cat-success.active { background-color: #f0fff4 !important; color: #198754 !important; border: 1px solid #d1e7dd !important; }
.btn-cat-warning.active { background-color: #fffcf0 !important; color: #ffc107 !important; border: 1px solid #fff3cd !important; }
.btn-dark.active { background-color: #434343 !important; color: white !important; }

/* --- Table Selector Card --- */
.table-selector-card {
  background: #ffffff;
  padding: 10px 24px;
  border-radius: 18px;
  box-shadow: 0 8px 20px rgba(0,0,0,0.04);
  border: 1px solid #f1f1f1;
  text-align: center;
  min-width: 140px;
}

.table-label {
  display: block;
  font-size: 0.85rem;
  color: #95a5a6;
  margin-bottom: 2px;
  font-weight: 500;
}

.table-select-custom {
  border: none;
  background: transparent;
  color: #0d6efd;
  font-size: 1.3rem;
  font-weight: 800;
  padding: 0;
  cursor: pointer;
  width: 100%;
  text-align: center;
}

.table-select-custom:focus {
  outline: none;
}

/* --- Food Card --- */
.food-card {
  background: #ffffff;
  border-radius: 18px;
  overflow: hidden;
  border: 1px solid #f1f1f1;
  transition: all 0.3s ease;
  cursor: pointer;
}

.food-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 10px 20px rgba(0,0,0,0.08);
}

.food-image-wrapper {
  width: 100%;
  aspect-ratio: 1/1;
  background: #f8f9fa;
}

.food-image-wrapper img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.price-text {
  color: #27ae60;
  font-weight: 700;
  font-size: 1.1rem;
}

.cart-scroll-area {
  max-height: 400px;
  overflow-y: auto;
}

.total-section {
  background: #fdfdfd;
  padding: 15px;
  border-radius: 15px;
}

.btn-danger.btn-lg {
  border-radius: 15px;
  padding: 15px;
  font-weight: 700;
  background: linear-gradient(45deg, #ff4757, #ff6b81);
  border: none;
}

.date-badge {
  background: #f1f2f6;
  padding: 5px 12px;
  border-radius: 10px;
  font-size: 0.85rem;
  color: #7f8c8d;
}
</style>