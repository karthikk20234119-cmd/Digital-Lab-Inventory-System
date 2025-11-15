'use strict';
const bcrypt = require('bcryptjs');

module.exports = {
  up: async (queryInterface, Sequelize) => {
    // Create departments
    const departments = await queryInterface.bulkInsert('departments', [
      {
        id: Sequelize.UUIDV4(),
        name: 'Computer Science and Engineering',
        code: 'CSE',
        description: 'Computer Science and Engineering Department',
        isActive: true,
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        name: 'Electrical and Electronics Engineering',
        code: 'EEE',
        description: 'Electrical and Electronics Engineering Department',
        isActive: true,
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        name: 'Mechanical Engineering',
        code: 'MECH',
        description: 'Mechanical Engineering Department',
        isActive: true,
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        name: 'Civil Engineering',
        code: 'CIVIL',
        description: 'Civil Engineering Department',
        isActive: true,
        createdAt: new Date(),
        updatedAt: new Date()
      }
    ], { returning: true });

    // Get department IDs
    const deptIds = await queryInterface.sequelize.query(
      'SELECT id FROM departments ORDER BY "createdAt"',
      { type: Sequelize.QueryTypes.SELECT }
    );

    const cseDept = deptIds[0];
    const eeeDept = deptIds[1];
    const mechDept = deptIds[2];
    const civilDept = deptIds[3];

    // Hash password
    const hashedPassword = await bcrypt.hash('Admin@123', 10);

    // Create admin user
    await queryInterface.bulkInsert('users', [
      {
        id: Sequelize.UUIDV4(),
        email: 'admin@labinventory.com',
        password: hashedPassword,
        firstName: 'System',
        lastName: 'Administrator',
        role: 'Admin',
        departmentId: cseDept.id,
        phone: '+1234567890',
        isActive: true,
        isEmailVerified: true,
        twoFactorEnabled: false,
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        email: 'cse.head@labinventory.com',
        password: hashedPassword,
        firstName: 'CSE',
        lastName: 'Department Head',
        role: 'DepartmentHead',
        departmentId: cseDept.id,
        phone: '+1234567891',
        isActive: true,
        isEmailVerified: true,
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        email: 'lab.manager@labinventory.com',
        password: hashedPassword,
        firstName: 'Lab',
        lastName: 'Manager',
        role: 'LabManager',
        departmentId: cseDept.id,
        phone: '+1234567892',
        isActive: true,
        isEmailVerified: true,
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        email: 'technician@labinventory.com',
        password: hashedPassword,
        firstName: 'Lab',
        lastName: 'Technician',
        role: 'Technician',
        departmentId: cseDept.id,
        phone: '+1234567893',
        isActive: true,
        isEmailVerified: true,
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        email: 'student@labinventory.com',
        password: hashedPassword,
        firstName: 'Test',
        lastName: 'Student',
        role: 'Student',
        departmentId: cseDept.id,
        phone: '+1234567894',
        isActive: true,
        isEmailVerified: true,
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        email: 'auditor@labinventory.com',
        password: hashedPassword,
        firstName: 'System',
        lastName: 'Auditor',
        role: 'Auditor',
        departmentId: cseDept.id,
        phone: '+1234567895',
        isActive: true,
        isEmailVerified: true,
        createdAt: new Date(),
        updatedAt: new Date()
      }
    ]);

    // Update department heads
    const headIds = await queryInterface.sequelize.query(
      'SELECT id FROM users WHERE role = \'DepartmentHead\'',
      { type: Sequelize.QueryTypes.SELECT }
    );

    if (headIds.length > 0) {
      await queryInterface.sequelize.query(
        `UPDATE departments SET "headId" = '${headIds[0].id}' WHERE code = 'CSE'`
      );
    }

    // Create asset categories
    await queryInterface.bulkInsert('asset_categories', [
      {
        id: Sequelize.UUIDV4(),
        name: 'Laptops',
        description: 'Laptop computers',
        type: 'Durable',
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        name: 'Microcontrollers',
        description: 'Arduino, Raspberry Pi, etc.',
        type: 'Durable',
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        name: 'Resistors',
        description: 'Electronic resistors',
        type: 'Consumable',
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        name: 'Cables',
        description: 'USB, HDMI, and other cables',
        type: 'Consumable',
        createdAt: new Date(),
        updatedAt: new Date()
      },
      {
        id: Sequelize.UUIDV4(),
        name: 'Lab Equipment',
        description: 'General lab equipment',
        type: 'Durable',
        createdAt: new Date(),
        updatedAt: new Date()
      }
    ]);
  },

  down: async (queryInterface, Sequelize) => {
    await queryInterface.bulkDelete('asset_categories', null, {});
    await queryInterface.bulkDelete('users', null, {});
    await queryInterface.bulkDelete('departments', null, {});
  }
};

