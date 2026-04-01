<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json; charset=UTF-8");

date_default_timezone_set("Asia/Bangkok");
include "condb.php";

$type = $_GET['type'] ?? '';

try {
    switch ($type) {
case "day":
            
            $date = $_GET['date'] ?? date('Y-m-d');
            
            $sql = "SELECT o.id, o.order_date, SUM(oi.quantity * oi.price) as total
                    FROM orders o
                    INNER JOIN order_items oi ON o.id = oi.order_id
                    WHERE o.status = 'เสร็จแล้ว' 
                    AND DATE(o.order_date) = :date
                    GROUP BY o.id 
                    ORDER BY o.order_date DESC";
            
            $stmt = $conn->prepare($sql);
            $stmt->execute([':date' => $date]);
            
            $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
            
            // แปลงค่า total เป็น float เพื่อให้ Chart.js นำไปคำนวณได้
            foreach ($rows as &$r) { 
                $r['total'] = (float)$r['total']; 
            }
            
            echo json_encode($rows);
            break;

        case "week":
            $year = $_GET['year'] ?? date('Y');
            $sql = "SELECT WEEK(o.order_date, 1) as week, SUM(oi.quantity * oi.price) as total
                    FROM orders o
                    INNER JOIN order_items oi ON o.id = oi.order_id
                    WHERE o.status = 'เสร็จแล้ว' AND YEAR(o.order_date) = :year
                    GROUP BY WEEK(o.order_date, 1)
                    ORDER BY week ASC";
            $stmt = $conn->prepare($sql);
            $stmt->execute([':year' => $year]);
            $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

            $weeks = [];
            for ($i = 1; $i <= 53; $i++) { $weeks[$i] = ["week" => $i, "total" => 0]; }
            foreach ($data as $row) {
                $weekNum = (int)$row['week'];
                if($weekNum > 0) $weeks[$weekNum]["total"] = (float)$row['total'];
            }
            echo json_encode(array_values($weeks));
            break;

        case "month":
            $year = $_GET['year'] ?? date('Y');
            $sql = "SELECT MONTH(o.order_date) as month, SUM(oi.quantity * oi.price) as total
                    FROM orders o
                    INNER JOIN order_items oi ON o.id = oi.order_id
                    WHERE o.status = 'เสร็จแล้ว' AND YEAR(o.order_date) = :year
                    GROUP BY MONTH(o.order_date)
                    ORDER BY month ASC";
            $stmt = $conn->prepare($sql);
            $stmt->execute([':year' => $year]);
            $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

            $months = [];
            for ($i = 1; $i <= 12; $i++) { $months[$i] = ["month" => $i, "total" => 0]; }
            foreach ($data as $row) {
                $monthNum = (int)$row['month'];
                $months[$monthNum]["total"] = (float)$row['total'];
            }
            echo json_encode(array_values($months));
            break;

        case "year":
            
            $sql = "SELECT YEAR(o.order_date) as year, SUM(oi.quantity * oi.price) as total
                    FROM orders o
                    INNER JOIN order_items oi ON o.id = oi.order_id
                    WHERE o.status = 'เสร็จแล้ว'
                    GROUP BY YEAR(o.order_date)
                    ORDER BY year ASC";
            $stmt = $conn->query($sql);
            $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
            foreach ($rows as &$r) { $r['total'] = (float)$r['total']; }
            echo json_encode($rows);
            break;

        case "top_product":
            $sql = "SELECT p.product_name, SUM(oi.quantity) as qty, SUM(oi.quantity * oi.price) as total_sales
                    FROM order_items oi
                    INNER JOIN products p ON p.product_id = oi.product_id
                    INNER JOIN orders o ON o.id = oi.order_id
                    WHERE o.status = 'เสร็จแล้ว'
                    GROUP BY oi.product_id
                    ORDER BY qty DESC
                    LIMIT 20";
            $stmt = $conn->query($sql);
            $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
            foreach ($rows as &$r) { 
                $r['qty'] = (int)$r['qty']; 
                $r['total_sales'] = (float)$r['total_sales'];
            }
            echo json_encode($rows);
            break;

        default:
            echo json_encode(["status" => "error", "message" => "Invalid type"]);
            break;
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>  