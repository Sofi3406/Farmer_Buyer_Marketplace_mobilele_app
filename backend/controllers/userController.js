const User = require('../models/User');
const Order = require('../models/Order');

const getUserProfile = async (req, res) => {
  const user = await User.findById(req.user._id).select('-password');
  res.json(user);
};

const updateUserProfile = async (req, res) => {
  const user = await User.findById(req.user._id);
  if (user) {
    user.name = req.body.name || user.name;
    user.location = req.body.location || user.location;
    if (req.body.farmDetails) user.farmDetails = req.body.farmDetails;
    const updatedUser = await user.save();
    res.json({
      _id: updatedUser._id,
      name: updatedUser.name,
      email: updatedUser.email,
      role: updatedUser.role,
      location: updatedUser.location
    });
  } else {
    res.status(404).json({ message: 'User not found' });
  }
};

// Admin only
const getAllUsers = async (req, res) => {
  const users = await User.find({}).select('-password');
  res.json(users);
};

const deleteUser = async (req, res) => {
  const user = await User.findById(req.params.id);
  if (user) {
    await user.deleteOne();
    res.json({ message: 'User removed' });
  } else {
    res.status(404).json({ message: 'User not found' });
  }
};

const getAnalytics = async (req, res) => {
  const totalUsers = await User.countDocuments();
  const totalFarmers = await User.countDocuments({ role: 'farmer' });
  const totalBuyers = await User.countDocuments({ role: 'buyer' });
  const totalOrders = await Order.countDocuments();
  const totalSales = await Order.aggregate([{ $group: { _id: null, total: { $sum: '$totalAmount' } } }]);
  res.json({
    totalUsers,
    totalFarmers,
    totalBuyers,
    totalOrders,
    totalSales: totalSales[0]?.total || 0
  });
};

module.exports = { getUserProfile, updateUserProfile, getAllUsers, deleteUser, getAnalytics };