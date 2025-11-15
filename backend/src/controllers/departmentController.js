const { Department, User } = require('../models');

// Get all departments
exports.getDepartments = async (req, res, next) => {
  try {
    const departments = await Department.findAll({
      where: { isActive: true },
      include: [
        {
          model: User,
          as: 'head',
          attributes: ['id', 'firstName', 'lastName', 'email']
        }
      ],
      order: [['name', 'ASC']]
    });

    res.json({
      success: true,
      data: departments
    });
  } catch (error) {
    next(error);
  }
};

// Get department by ID
exports.getDepartmentById = async (req, res, next) => {
  try {
    const department = await Department.findByPk(req.params.id, {
      include: [
        {
          model: User,
          as: 'head',
          attributes: ['id', 'firstName', 'lastName', 'email']
        }
      ]
    });

    if (!department) {
      return res.status(404).json({
        success: false,
        message: 'Department not found'
      });
    }

    res.json({
      success: true,
      data: department
    });
  } catch (error) {
    next(error);
  }
};

// Create department
exports.createDepartment = async (req, res, next) => {
  try {
    const { name, code, description, headId } = req.body;

    const department = await Department.create({
      name,
      code: code.toUpperCase(),
      description,
      headId
    });

    const createdDepartment = await Department.findByPk(department.id, {
      include: [
        {
          model: User,
          as: 'head',
          attributes: ['id', 'firstName', 'lastName', 'email']
        }
      ]
    });

    res.status(201).json({
      success: true,
      message: 'Department created successfully',
      data: createdDepartment
    });
  } catch (error) {
    next(error);
  }
};

// Update department
exports.updateDepartment = async (req, res, next) => {
  try {
    const department = await Department.findByPk(req.params.id);

    if (!department) {
      return res.status(404).json({
        success: false,
        message: 'Department not found'
      });
    }

    if (req.body.code) {
      req.body.code = req.body.code.toUpperCase();
    }

    await department.update(req.body);

    const updatedDepartment = await Department.findByPk(department.id, {
      include: [
        {
          model: User,
          as: 'head',
          attributes: ['id', 'firstName', 'lastName', 'email']
        }
      ]
    });

    res.json({
      success: true,
      message: 'Department updated successfully',
      data: updatedDepartment
    });
  } catch (error) {
    next(error);
  }
};

// Delete department
exports.deleteDepartment = async (req, res, next) => {
  try {
    const department = await Department.findByPk(req.params.id);

    if (!department) {
      return res.status(404).json({
        success: false,
        message: 'Department not found'
      });
    }

    await department.update({ isActive: false });

    res.json({
      success: true,
      message: 'Department deactivated successfully'
    });
  } catch (error) {
    next(error);
  }
};

