// models/file.js
module.exports = (sequelize, DataTypes) => {
    const File = sequelize.define('File', {
        file_name: {
            type: DataTypes.STRING,
            allowNull: false
        },
        s3_object_key: {
            type: DataTypes.STRING,
            allowNull: false,
            unique: true
        },
        file_type: {
            type: DataTypes.STRING,
            allowNull: false
        },
        size: {
            type: DataTypes.INTEGER,
            allowNull: false
        }
    });

    return File;
};