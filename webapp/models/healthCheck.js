module.exports = (sequelize, DataTypes) => {
  const HealthCheck = sequelize.define('HealthCheck', {
    id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      autoIncrement: true
    },
    datetime: {
      type: DataTypes.DATE,
      defaultValue: DataTypes.NOW
    },
  }, {
    timestamps: false,
  });


  return HealthCheck;
};
