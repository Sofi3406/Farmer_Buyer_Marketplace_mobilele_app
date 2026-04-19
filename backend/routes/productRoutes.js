const express = require('express');
const { protect } = require('../middleware/auth');
const roleCheck = require('../middleware/roleCheck');
const {
  addProduct,
  getProducts,
  updateProduct,
  deleteProduct
} = require('../controllers/productController');
const router = express.Router();

router.route('/')
  .get(getProducts)
  .post(protect, roleCheck('farmer'), addProduct);
router.route('/:id')
  .put(protect, roleCheck('farmer'), updateProduct)
  .delete(protect, roleCheck('farmer'), deleteProduct);

module.exports = router;