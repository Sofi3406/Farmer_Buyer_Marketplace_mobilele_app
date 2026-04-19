const express = require('express');
const { protect } = require('../middleware/auth');
const {
  createOrder,
  updateOrderStatus,
  getMyOrders
} = require('../controllers/orderController');
const router = express.Router();

router.route('/')
  .get(protect, getMyOrders)
  .post(protect, createOrder);
router.put('/:id/status', protect, updateOrderStatus);

module.exports = router;