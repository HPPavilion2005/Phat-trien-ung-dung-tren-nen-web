module.exports = {
    uiPort: process.env.PORT || 1880,
    mqttReconnectTime: 15000,
    serialReconnectTime: 15000,

    adminAuth: {
        type: "credentials",
        users: [{
            username: "admin",
            password: "$2b$08$PN.aS2nP5MKvOnYOUdL/3uodYUvJE0D6c1sk/cqAse6fPyCzDe2Ay",
            permissions: "*"
        }]
    },

    httpNodeCors: {
        origin: "*",
        methods: "GET,PUT,POST,DELETE,OPTIONS"
    },

    functionGlobalContext: { }
};
