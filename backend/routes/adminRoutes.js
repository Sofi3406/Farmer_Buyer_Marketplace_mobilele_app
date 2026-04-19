const express = require('express');
const { protect } = require('../middleware/auth');
const roleCheck = require('../middleware/roleCheck');
const { getAllUsers, deleteUser, getAnalytics } = require('../controllers/userController');
const router = express.Router();

router.use(protect, roleCheck('admin'));
router.get('/users', getAllUsers);
router.delete('/users/:id', deleteUser);
router.get('/analytics', getAnalytics);

module.exports = router;