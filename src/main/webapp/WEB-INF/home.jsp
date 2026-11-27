<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SmartMedicine IoT | Control Center</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=5">
</head>
<body>

    <!-- Top Navigation -->
    <nav class="navbar">
        <div class="brand">
            <div class="brand-logo">+</div>
            <div class="brand-text">
                <strong>SmartMedicine IoT</strong>
                <small>Connected Pill Dispenser &amp; Schedule Manager</small>
            </div>
        </div>

        <div class="nav-right">
            <div class="device-badge" id="sensorSyncBadge">
                <span class="pulse-dot"></span>
                <span>Daily Auto-Loop Active</span>
            </div>
            <div class="user-chip">Hi, ${sessionScope.loggedUser.fullName}</div>
            <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
        </div>
    </nav>

    <div class="container">

        <!-- Calculate Live KPI Counts -->
        <c:set var="total" value="0"/>
        <c:set var="taken" value="0"/>
        <c:set var="pending" value="0"/>
        <c:set var="missed" value="0"/>
        <c:forEach var="r" items="${reminders}">
            <c:set var="total" value="${total + 1}"/>
            <c:if test="${r.status == 'TAKEN'}"><c:set var="taken" value="${taken + 1}"/></c:if>
            <c:if test="${r.status == 'PENDING'}"><c:set var="pending" value="${pending + 1}"/></c:if>
            <c:if test="${r.status == 'MISSED'}"><c:set var="missed" value="${missed + 1}"/></c:if>
        </c:forEach>
        <c:set var="adherencePct" value="${total > 0 ? (taken * 100) / total : 0}"/>

        <!-- Hero Banner with Adherence Meter -->
        <div class="hero-strip">
            <div>
                <h1>Medicine Schedule &amp; Smart Box Monitor</h1>
                <p>Schedules repeat daily and automatically reset at 12:00 AM while syncing live with box sensors.</p>
            </div>
            <div class="adherence-box">
                <div class="adherence-top">
                    <span>Today's Adherence</span>
                    <span>${taken} / ${total} Doses</span>
                </div>
                <div class="progress-track">
                    <div class="progress-fill" style="width: ${adherencePct}%;"></div>
                </div>
            </div>
        </div>

        <!-- KPI Summary Row -->
        <div class="kpi-grid">
            <div class="kpi-card kpi-blue">
                <div><span>Daily Schedules</span><h2>${total}</h2></div>
                <div class="kpi-icon">&#128197;</div>
            </div>
            <div class="kpi-card kpi-green">
                <div><span>Doses Taken</span><h2>${taken}</h2></div>
                <div class="kpi-icon">&#10004;</div>
            </div>
            <div class="kpi-card kpi-amber">
                <div><span>Pending Doses</span><h2>${pending}</h2></div>
                <div class="kpi-icon">&#9200;</div>
            </div>
            <div class="kpi-card kpi-red">
                <div><span>Missed Doses</span><h2>${missed}</h2></div>
                <div class="kpi-icon">&#9888;</div>
            </div>
        </div>

        <!-- Main 2-Column Workspace -->
        <div class="workspace">

            <!-- Left: Schedule Form + 4-Slot Hardware Visualizer -->
            <div style="display: flex; flex-direction: column; gap: 22px;">

                <div class="card">
                    <div class="card-title">
                        <h3>${empty editItem ? 'New Daily Reminder' : 'Edit Daily Reminder'}</h3>
                        <span>${empty editItem ? 'Repeats Daily' : 'Editing #' += editItem.id}</span>
                    </div>

                    <form action="${pageContext.request.contextPath}/${empty editItem ? 'add' : 'update'}" method="post">
                        <c:if test="${not empty editItem}">
                            <input type="hidden" name="id" value="${editItem.id}"/>
                        </c:if>

                        <div class="form-group">
                            <label>Medicine Name &amp; Dosage</label>
                            <input type="text" name="medicine" placeholder="e.g., Biosheart 500mg"
                                   value="${editItem.medicine}" required/>
                        </div>

                        <div class="form-group">
                            <label>Select Pill Box Compartment</label>
                            <c:set var="selectedBox" value="${empty editItem ? 1 : editItem.box}"/>
                            <div class="slot-selector">
                                <label class="slot-option">
                                    <input type="radio" name="box" value="1" ${selectedBox == 1 ? 'checked' : ''}/>
                                    <span>Slot 1</span>
                                </label>
                                <label class="slot-option">
                                    <input type="radio" name="box" value="2" ${selectedBox == 2 ? 'checked' : ''}/>
                                    <span>Slot 2</span>
                                </label>
                                <label class="slot-option">
                                    <input type="radio" name="box" value="3" ${selectedBox == 3 ? 'checked' : ''}/>
                                    <span>Slot 3</span>
                                </label>
                                <label class="slot-option">
                                    <input type="radio" name="box" value="4" ${selectedBox == 4 ? 'checked' : ''}/>
                                    <span>Slot 4</span>
                                </label>
                            </div>
                        </div>

                        <!-- One-Click + Dropdown Time Picker -->
                        <div class="form-group">
                            <label>Daily Reminder Time</label>
                            <div class="time-presets">
                                <button type="button" class="preset-btn" onclick="setPreset('08','00','AM', this)">08:00 AM</button>
                                <button type="button" class="preset-btn" onclick="setPreset('01','00','PM', this)">01:00 PM</button>
                                <button type="button" class="preset-btn" onclick="setPreset('06','00','PM', this)">06:00 PM</button>
                                <button type="button" class="preset-btn" onclick="setPreset('09','00','PM', this)">09:00 PM</button>
                            </div>

                            <div class="time-dropdowns">
                                <select id="selHour" onchange="updateHiddenTime()">
                                    <option value="01">01 hr</option>
                                    <option value="02">02 hr</option>
                                    <option value="03">03 hr</option>
                                    <option value="04">04 hr</option>
                                    <option value="05">05 hr</option>
                                    <option value="06">06 hr</option>
                                    <option value="07">07 hr</option>
                                    <option value="08" selected>08 hr</option>
                                    <option value="09">09 hr</option>
                                    <option value="10">10 hr</option>
                                    <option value="11">11 hr</option>
                                    <option value="12">12 hr</option>
                                </select>

                                <select id="selMin" onchange="updateHiddenTime()">
                                    <option value="00">00 min</option>
                                    <option value="05">05 min</option>
                                    <option value="10">10 min</option>
                                    <option value="15">15 min</option>
                                    <option value="20">20 min</option>
                                    <option value="25">25 min</option>
                                    <option value="30" selected>30 min</option>
                                    <option value="35">35 min</option>
                                    <option value="40">40 min</option>
                                    <option value="45">45 min</option>
                                    <option value="50">50 min</option>
                                    <option value="55">55 min</option>
                                </select>

                                <select id="selPeriod" onchange="updateHiddenTime()">
                                    <option value="AM" selected>AM</option>
                                    <option value="PM">PM</option>
                                </select>
                            </div>

                            <input type="hidden" name="remindTime" id="remindTimeInput"
                                   value="${empty editItem.remindTime ? '08:30 AM' : editItem.remindTime}"/>
                        </div>

                        <c:if test="${not empty editItem}">
                            <div class="form-group">
                                <label>Dose Status</label>
                                <select name="status">
                                    <option value="PENDING" ${editItem.status == 'PENDING' ? 'selected' : ''}>PENDING</option>
                                    <option value="TAKEN" ${editItem.status == 'TAKEN' ? 'selected' : ''}>TAKEN</option>
                                    <option value="MISSED" ${editItem.status == 'MISSED' ? 'selected' : ''}>MISSED</option>
                                </select>
                            </div>
                        </c:if>

                        <button type="submit" class="btn-submit">
                            ${empty editItem ? '+ Save Daily Schedule' : 'Update Schedule'}
                        </button>
                        <c:if test="${not empty editItem}">
                            <a href="${pageContext.request.contextPath}/" class="btn-cancel">Cancel Editing</a>
                        </c:if>
                    </form>
                </div>

                <!-- Live 4-Compartment Smart Pill Box Hardware Map -->
                <c:set var="s1" value="Empty"/><c:set var="t1" value="Unassigned"/>
                <c:set var="s2" value="Empty"/><c:set var="t2" value="Unassigned"/>
                <c:set var="s3" value="Empty"/><c:set var="t3" value="Unassigned"/>
                <c:set var="s4" value="Empty"/><c:set var="t4" value="Unassigned"/>
                <c:forEach var="r" items="${reminders}">
                    <c:if test="${r.box == 1}"><c:set var="s1" value="${r.medicine}"/><c:set var="t1" value="${r.remindTime}"/></c:if>
                    <c:if test="${r.box == 2}"><c:set var="s2" value="${r.medicine}"/><c:set var="t2" value="${r.remindTime}"/></c:if>
                    <c:if test="${r.box == 3}"><c:set var="s3" value="${r.medicine}"/><c:set var="t3" value="${r.remindTime}"/></c:if>
                    <c:if test="${r.box == 4}"><c:set var="s4" value="${r.medicine}"/><c:set var="t4" value="${r.remindTime}"/></c:if>
                </c:forEach>

                <div class="card">
                    <div class="card-title">
                        <h3>Smart Pill Box Bays</h3>
                        <span>4 Sensors Linked</span>
                    </div>
                    <div class="pillbox-chassis">
                        <div class="bay ${s1 != 'Empty' ? 'filled' : ''}">
                            <div class="bay-header"><span>BAY 01</span><span class="bay-led"></span></div>
                            <div class="bay-med">${s1}</div>
                            <div class="bay-time">${t1}</div>
                        </div>
                        <div class="bay ${s2 != 'Empty' ? 'filled' : ''}">
                            <div class="bay-header"><span>BAY 02</span><span class="bay-led"></span></div>
                            <div class="bay-med">${s2}</div>
                            <div class="bay-time">${t2}</div>
                        </div>
                        <div class="bay ${s3 != 'Empty' ? 'filled' : ''}">
                            <div class="bay-header"><span>BAY 03</span><span class="bay-led"></span></div>
                            <div class="bay-med">${s3}</div>
                            <div class="bay-time">${t3}</div>
                        </div>
                        <div class="bay ${s4 != 'Empty' ? 'filled' : ''}">
                            <div class="bay-header"><span>BAY 04</span><span class="bay-led"></span></div>
                            <div class="bay-med">${s4}</div>
                            <div class="bay-time">${t4}</div>
                        </div>
                    </div>
                </div>

            </div>

            <!-- Right: Active Schedules Table -->
            <div class="card">
                <div class="card-title">
                    <h3>Active Daily Schedules</h3>
                    <span>Auto-resets daily at 12:00 AM</span>
                </div>

                <c:choose>
                    <c:when test="${empty reminders}">
                        <div style="text-align: center; padding: 48px 20px; color: #64748b;">
                            <div style="font-size: 2rem; margin-bottom: 8px;">&#128138;</div>
                            <strong style="color: #0f172a;">No medicine schedules configured</strong>
                            <p style="font-size: 0.88rem; margin-top: 4px;">Use the form on the left to assign a medicine to Slot 1-4.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Medicine</th>
                                        <th>Compartment</th>
                                        <th>Daily Time</th>
                                        <th>Status</th>
                                        <th>Sensor &amp; Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="r" items="${reminders}">
                                        <tr>
                                            <td>
                                                <div style="font-weight: 700; color: #0f172a;">${r.medicine}</div>
                                                <div style="font-size: 0.76rem; color: #64748b;">Schedule #${r.id} &bull; Daily</div>
                                            </td>
                                            <td><span class="bay-pill">Slot ${r.box}</span></td>
                                            <td><span class="time-pill">${r.remindTime}</span></td>
                                            <td><span class="status-tag status-${r.status}">${r.status}</span></td>
                                            <td>
                                                <div class="action-row">
                                                    <c:choose>
                                                        <c:when test="${r.status == 'TAKEN'}">
                                                            <span class="info-taken">&#10004; Taken (Sensor)</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="info-no">&#10006; No (Awaiting Sensor)</span>
                                                        </c:otherwise>
                                                    </c:choose>

                                                    <a href="${pageContext.request.contextPath}/edit?id=${r.id}" class="btn-act edit">Edit</a>

                                                    <form action="${pageContext.request.contextPath}/delete" method="post" style="display:inline;">
                                                        <input type="hidden" name="id" value="${r.id}"/>
                                                        <button type="submit" class="btn-act del" onclick="return confirm('Remove this daily schedule?')">Delete</button>
                                                    </form>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

        </div>
    </div>

    <script>
        function updateHiddenTime() {
            var h = document.getElementById("selHour").value;
            var m = document.getElementById("selMin").value;
            var p = document.getElementById("selPeriod").value;
            document.getElementById("remindTimeInput").value = h + ":" + m + " " + p;
        }

        function setPreset(h, m, p, btn) {
            document.getElementById("selHour").value = h;
            document.getElementById("selMin").value = m;
            document.getElementById("selPeriod").value = p;
            updateHiddenTime();

            var buttons = document.querySelectorAll(".preset-btn");
            for (var i = 0; i < buttons.length; i++) {
                buttons[i].classList.remove("active");
            }
            if (btn) btn.classList.add("active");
        }

        window.onload = function () {
            var existing = document.getElementById("remindTimeInput").value.trim();
            var match = existing.match(/^(\d{1,2}):(\d{2})\s*(AM|PM)?$/i);
            if (match) {
                var hr = parseInt(match[1], 10);
                var min = match[2];
                var period = match[3] ? match[3].toUpperCase() : (hr >= 12 ? "PM" : "AM");
                if (hr === 0) hr = 12;
                if (hr > 12) hr = hr - 12;
                var hrStr = (hr < 10 ? "0" : "") + hr;

                document.getElementById("selHour").value = hrStr;
                document.getElementById("selMin").value = min;
                document.getElementById("selPeriod").value = period;
            }
            updateHiddenTime();
            startSensorLiveSync();
        };

        // Automatically refreshes UI on sensor trigger AND at midnight daily reset
        function startSensorLiveSync() {
            var baseState = null;
            var isEditing = ${not empty editItem};
            if (isEditing) return;

            setInterval(function () {
                fetch("${pageContext.request.contextPath}/api/live-state")
                    .then(function (res) { return res.text(); })
                    .then(function (latestState) {
                        if (baseState === null) {
                            baseState = latestState;
                        } else if (baseState !== latestState) {
                            window.location.reload();
                        }
                    })
                    .catch(function () {});
            }, 2000);
        }
    </script>

</body>
</html>