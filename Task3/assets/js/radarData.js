function load(data) {
    radar_visualization({
     // repo_url: "https://github.com/zalando/tech-radar",
     // title: "Zalando Tech Radar",
     // date: data.date,
      font_family: "Montserrat",
      quadrants: [
        { name: "Данные" }, // 0
        { name: "Инфраструктура" }, // 1
        { name: "Архитектура и Технологии" }, // 2
        { name: "ЯП и инструменты" }, // 3
      ],
      rings: [
        { name: "USE", color: "#5ba300" }, // 0
        { name: "TRIAL", color: "#009eb0" }, // 1
        { name: "ASSESS", color: "#c7ba00" }, // 2
        { name: "HOLD", color: "#e09b96" } //3
      ],
      entries: data.entries
    });
}

const data = {
    "date": "2025.02",
    "entries": [
      {
        "quadrant": 1,
        "ring": 0,
        "label": "Yandex Cloud",
        "active": true,
        "moved": 0
      },
      
      {
        "quadrant": 2,
        "ring": 0,
        "label": "Data Mesh",
        "active": true,
        "moved": 0
      },
      {
        "quadrant": 3,
        "ring": 0,
        "label": "Power BI",
        "active": true,
        "moved": 0
      },
      {
        "quadrant": 3,
        "ring": 0,
        "label": "Python",
        "active": true,
        "moved": 0
      },
      {
        "quadrant": 3,
        "ring": 0,
        "label": "Golang",
        "active": true,
        "moved": 0
      },
      {
        "quadrant": 3,
        "ring": 0,
        "label": "Java",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 0,
        "ring": 0,
        "label": "YDB",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 1,
        "ring": 0,
        "label": "Kubernetes",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 2,
        "ring": 0,
        "label": "Docker",
        "active": true,
        "moved": 0
      },
      
        {
        "quadrant": 0,
        "ring": 1,
        "label": "Дата-продукты",
        "active": true,
        "moved": 0
      },
        {
        "quadrant": 1,
        "ring": 1,
        "label": "Kafka",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 1,
        "ring": 1,
        "label": "Yandex Message Queue",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 3,
        "ring": 1,
        "label": "data build tool",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 3,
        "ring": 1,
        "label": "Apache Airflow",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 3,
        "ring": 1,
        "label": "Yandex Data Proc",
        "active": true,
        "moved": 0
      },
        {
        "quadrant": 0,
        "ring": 2,
        "label": "Data Lake",
        "active": true,
        "moved": 0
      },
        {
        "quadrant": 0,
        "ring": 2,
        "label": "Графовые базы данных",
        "active": true,
        "moved": 0
      },
        {
        "quadrant": 2,
        "ring": 2,
        "label": "Сервисы ML Ops",
        "active": true,
        "moved": 0
      },
         {
        "quadrant": 1,
        "ring": 3,
        "label": "SQL Server 2008",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 3,
        "ring": 3,
        "label": "PowerBuilder",
        "active": true,
        "moved": 0
      },
       {
        "quadrant": 1,
        "ring": 3,
        "label": "Apache Camel",
        "active": true,
        "moved": 0
      },
    ]
  }
  
  load(data);
  
