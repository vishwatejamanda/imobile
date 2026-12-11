import Foundation

enum SampleStatementData {
    /// Combined ICICI Bank Statement (Credits + Debits, Jun 2026 - Dec 2026) for A/C 004001665644,
    /// interleaved chronologically newest-first for the iMobile Pay passbook view.
    static let transactions: [BankTransaction] = {
        let all = creditAndMarkedTransactions + SampleDebitDataPart1.transactions + SampleDebitDataPart2.transactions
        return all.sorted { lhs, rhs in
            let lKey = sortKey(for: lhs.date)
            let rKey = sortKey(for: rhs.date)
            if lKey != rKey {
                return lKey > rKey
            }
            return lhs.serialNumber > rhs.serialNumber
        }
    }()

    private static func sortKey(for dateString: String) -> Int {
        let parts = dateString.split(separator: ".")
        guard parts.count == 3,
              let day = Int(parts[0]),
              let month = Int(parts[1]),
              let year = Int(parts[2]) else {
            return 0
        }
        return year * 10000 + month * 100 + day
    }

    private static let creditAndMarkedTransactions: [BankTransaction] = [
        BankTransaction(serialNumber: 78, date: "06.12.2026", title: "SATYA NAMDULA", remarks: "UPI/VURA SATYA/XXvura@ybl/Payment fr/HDFC BANK/729608925760/YBL1eccd25ae8bf419484c2a916b9c2272e", amount: 35700.00, balanceAfter: 5501.61, type: .debit),
        BankTransaction(serialNumber: 77, date: "01.12.2026", title: "MICRON LIMITED", remarks: "NEFT-CITIN26738186246-MICRON LIMITED SERVICES LIMITED-02743853 SALARY NOV b5aa05b70d", amount: 41900.00, balanceAfter: 41900.00),
        BankTransaction(serialNumber: 76, date: "29.11.2026", title: "PADMA MAND", remarks: "UPI/PADMA MAND/XX7596@axl/Payment fr/State Bank/027463130786/AXL967052972501475c9a7bcf9432466dc6", amount: 5000.00, balanceAfter: 5000.00, type: .debit),
        BankTransaction(serialNumber: 75, date: "27.11.2026", title: "Vatsa Chai", remarks: "UPI/Vatsa Chai/XX8152@ybl/Payment fr/AIRTEL PAY/132649249944/YBL5b7fb9fdbee8452b991c7190455ff2c2", amount: 280.00, balanceAfter: 280.96),
        BankTransaction(serialNumber: 74, date: "25.11.2026", title: "SATLA VIVE", remarks: "UPI/SATLA VIVE/XXek-1@okaxis/UPI/UNION BANK/669594376190/AXI97259acddd1c4248be7b2b1c6e6ddb5d", amount: 500.00, balanceAfter: 500.55),
        BankTransaction(serialNumber: 73, date: "25.11.2026", title: "SATLA VIVE", remarks: "UPI/SATLA VIVE/XXek-1@okaxis/UPI/UNION BANK/669531136273/AXI8e5b291c390343e087b726dc7c34ff6c", amount: 6500.00, balanceAfter: 6500.55),
        BankTransaction(serialNumber: 72, date: "19.11.2026", title: "Vatsa Chai", remarks: "UPI/Vatsa Chai/XX8152@ybl/Payment fr/AIRTEL PAY/671696160583/YBLf0222883a4d84b79b1dc72162f788b20", amount: 150.00, balanceAfter: 155.55),
        BankTransaction(serialNumber: 71, date: "18.11.2026", title: "PADMA MAND", remarks: "UPI/PADMA MAND/XX7596@axl/Payment fr/State Bank/218684336522/AXL75fe47f3e29941f4b5dd4c25b5dc9ff0", amount: 90.00, balanceAfter: 94.55),
        BankTransaction(serialNumber: 70, date: "17.11.2026", title: "Gudipudi P", remarks: "UPI/Gudipudi P/XXabha@axl/Payment fr/State Bank/246120775701/AXL52c02ca03fc3480c916e2b823f136bad", amount: 2300.00, balanceAfter: 2306.55),
        BankTransaction(serialNumber: 69, date: "08.11.2026", title: "Vatsa Chai", remarks: "UPI/Vatsa Chai/XX8152@ybl/Payment fr/AIRTEL PAY/484372063384/YBLed31ce34e5024f11a17d9fdbf1bb2799", amount: 700.00, balanceAfter: 857.55),
        BankTransaction(serialNumber: 68, date: "07.11.2026", title: "NPCI BHIM", remarks: "UPI/NPCI BHIM/XXback@hdfcban/BHIMCASHBA/HDFC BANK/104433004425/HDF2E38EFB793B14BB485C17AF364925EB3", amount: 10.00, balanceAfter: 157.55),
        BankTransaction(serialNumber: 67, date: "07.11.2026", title: "Amazon Sel", remarks: "MMT/IMPS/631113219113/PCXUUEUI2BYBUYZ/Amazon Sel/HSBC Bank", amount: 358.00, balanceAfter: 358.55),
        BankTransaction(serialNumber: 66, date: "06.11.2026", title: "RAHUL VERM", remarks: "UPI/RAHUL VERM/XX4394@ptyes/Sent using/CANARA BAN/318554490149/PTM34029d74be204ef7a8b9d56ddb3d7d5e", amount: 882.00, balanceAfter: 882.55),
        BankTransaction(serialNumber: 65, date: "04.11.2026", title: "MANDA PADM", remarks: "UPI/MANDA PADM/XX2344@ybl/Payment fr/Kotak Mahi/591422731395/YBL5172a57c6aee49ab95297eb4bb526898", amount: 1.00, balanceAfter: 4273.55),
        BankTransaction(serialNumber: 64, date: "04.11.2026", title: "MANDA PADM", remarks: "UPI/MANDA PADM/XX2344@axl/Payment fr/Kotak Mahi/368762433769/AXLe50b7a0fe614404f95df5d46bdfdd2fe", amount: 1.00, balanceAfter: 4272.55),
        BankTransaction(serialNumber: 63, date: "04.11.2026", title: "Credit trxn", remarks: "BY CASH -KHAMMAM SELF", amount: 12000.00, balanceAfter: 12044.96),
        BankTransaction(serialNumber: 62, date: "03.11.2026", title: "flipkart", remarks: "UPI/flipkart/XXpayu@axisban/FLIPKART I/AXIS BANK/812714193076/AXI1a907effd72d48369485a812f0476323", amount: 50.00, balanceAfter: 715.96),
        BankTransaction(serialNumber: 61, date: "01.11.2026", title: "MANDA HARS", remarks: "UPI/MANDA HARS/XX35-3@ibl/Payment fr/ICICI Bank/770642081012/IBL8d1fbc50186e4281b823d5209548017d", amount: 3000.00, balanceAfter: 4398.41),
        BankTransaction(serialNumber: 60, date: "27.10.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/XX7920@ptyes/Sent using/State Bank/616898469941/PTMf7dd72462d33462f8427504e35d12ea8", amount: 500.00, balanceAfter: 3955.73),
        BankTransaction(serialNumber: 59, date: "25.10.2026", title: "Amazon Sel", remarks: "MMT/IMPS/629817366515/PCXAUURBMLIM5OC/Amazon Sel/HSBC Bank", amount: 252.00, balanceAfter: 3749.08),
        BankTransaction(serialNumber: 58, date: "23.10.2026", title: "MYNTRA DES", remarks: "UPI/MYNTRA DES/XXntra@citiban/N34OFp3xO1/CITIBANK C/629699884631/CITIPX99177ebdc41045ffaee347c9bb7ed", amount: 360.00, balanceAfter: 4928.78),
        BankTransaction(serialNumber: 57, date: "19.10.2026", title: "rcode", remarks: "MMT/IMPS/629222217332/rcode/RenName to MANDA VISH", amount: 339.61, balanceAfter: 7428.78),
        BankTransaction(serialNumber: 56, date: "19.10.2026", title: "MANDA HARS", remarks: "UPI/MANDA HARS/XX35-3@ibl/Payment fr/ICICI Bank/706027209194/IBL9a2f562204084fcd94f128170e76dfd1", amount: 1000.00, balanceAfter: 7089.17),
        BankTransaction(serialNumber: 55, date: "19.10.2026", title: "MANDA HARS", remarks: "UPI/MANDA HARS/XX35-3@ibl/Payment fr/ICICI Bank/669253806838/IBLbde52fabca874308b60c324823f63d0d", amount: 3890.00, balanceAfter: 11184.07),
        BankTransaction(serialNumber: 54, date: "19.10.2026", title: "THE NEW INDIA ASSURANCE COMPANY LIMITED", remarks: "NEFT-AXISCN1505772542-THE NEW INDIA ASSURANCE COMPANY LIMITED-CUST THE NEW INDIA-921020047956535-UT", amount: 3500.00, balanceAfter: 7294.07),
        BankTransaction(serialNumber: 53, date: "14.10.2026", title: "MYNTRA DES", remarks: "UPI/MYNTRA DES/XXntra@citiban/jSu0OGUfnd/CITIBANK C/628799872386/CITIPX5a6ef163ec0f43e782decffbd1a5a", amount: 735.00, balanceAfter: 7692.92),
        BankTransaction(serialNumber: 52, date: "14.10.2026", title: "ONE97 COMM", remarks: "UPI/ONE97 COMM/XXytm3@axisban/payment on/AXIS BANK/275979682876/AXI4b15ac83bd344dffa9105f92182d6b7e", amount: 10.00, balanceAfter: 7323.92),
        BankTransaction(serialNumber: 51, date: "11.10.2026", title: "PADMA MAND", remarks: "UPI/PADMA MAND/XX7596@axl/Payment fr/State Bank/611135831964/AXL6a8078c3652a492a824fc210495aaeec", amount: 10900.00, balanceAfter: 10907.42),
        BankTransaction(serialNumber: 50, date: "09.10.2026", title: "VENKATA TRADERS LIMITED", remarks: "NEFT-CITIN26743297476-TATA CONSULTANCY SERVICES LIMITED-02743853 FFS OCT 202-0004794451-CITI0100000", amount: 4191.00, balanceAfter: 12425.92),
        BankTransaction(serialNumber: 49, date: "05.10.2026", title: "MANDA HARS", remarks: "UPI/MANDA HARS/XX35-3@ibl/Payment fr/ICICI Bank/089785518437/IBLa0eddb0a7d4f4647bc05ea13af5f1618", amount: 1.00, balanceAfter: 10291.42),
        BankTransaction(serialNumber: 48, date: "04.10.2026", title: "MANDA PADM", remarks: "UPI/MANDA PADM/XX2344@nyes/Paid via N/Kotak Mahi/005556467789/YBN20261004111902179902018006876160", amount: 4920.00, balanceAfter: 12796.94),
        BankTransaction(serialNumber: 47, date: "02.10.2026", title: "Razorpay", remarks: "UPI/Razorpay/XXrpay@axisban/MediBuddRe/AXIS BANK/876515502756/AXI9df17419cb0c4e178c1422cce221ab48", amount: 1461.00, balanceAfter: 16415.58),
        BankTransaction(serialNumber: 46, date: "01.10.2026", title: "MICRON LIMITED", remarks: "NEFT-HDFCH01296563550-SERVICES BEN-0001NEFT VISHWATE-00601110003419-HDFC0000240", amount: 3900.00, balanceAfter: 22253.18),
        BankTransaction(serialNumber: 45, date: "30.09.2026", title: "MICRON LIMITED", remarks: "NEFT-CITIN26738186246-MICRON LIMITED SERVICES LIMITED-02743853 SALARY SEP-0004794451-CITI0100000", amount: 38902.00, balanceAfter: 380001.00),
        BankTransaction(serialNumber: 44, date: "30.09.2026", title: "Credit trxn", remarks: "004001665644:Int.Pd:30-06-2026 to 29-09-2026", amount: 56.00, balanceAfter: 99.00),
        BankTransaction(serialNumber: 43, date: "28.09.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/XX9519@superye/Paid via S/AIRTEL PAY/663762112322/SMY5845001233994E57972F4E109F01407B", amount: 500.00, balanceAfter: 781.00),
        BankTransaction(serialNumber: 42, date: "26.09.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/XX9519@superye/Paid via S/AIRTEL PAY/663532100727/SMY68542F9820184C669CF12ABF206E764A", amount: 91.00, balanceAfter: 528.38),
        BankTransaction(serialNumber: 41, date: "26.09.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/XX9519@superye/Paid via S/AIRTEL PAY/663531719031/SMY91EFA161EE6E46BE9228129CC1A9A029", amount: 10.00, balanceAfter: 437.38),
        BankTransaction(serialNumber: 40, date: "26.09.2026", title: "NAVI LIMIT", remarks: "UPI/NAVI LIMIT/XXited@idfcban/NAVI LIMIT/IDFC FIRST/626982132674/IDFRPTgcMz8F9uPl1PPt0OJ8ab0F6Fp1rLr", amount: 57.00, balanceAfter: 427.38),
        BankTransaction(serialNumber: 39, date: "26.09.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/XX9519@nyes/Navi UPI/AIRTEL PAY/005324307461/YBN20260926150059281898727424050000", amount: 1.00, balanceAfter: 370.38),
        BankTransaction(serialNumber: 38, date: "26.09.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/XX9519@nyes/Navi UPI/AIRTEL PAY/005324326652/YBN20260926150059281898727424070000", amount: 5.00, balanceAfter: 369.38),
        BankTransaction(serialNumber: 37, date: "26.09.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/XX9519@nyes/Navi UPI/AIRTEL PAY/005324253907/YBN20260926150059281898727424000000", amount: 1.00, balanceAfter: 364.38),
        BankTransaction(serialNumber: 36, date: "26.09.2026", title: "NAVI LIMIT", remarks: "UPI/NAVI LIMIT/XXited@idfcban/NAVI LIMIT/IDFC FIRST/626982035803/IDFRPTgbZ4jrH8vw4IumYU0YtNazJb9bMmX", amount: 11.00, balanceAfter: 363.38),
        BankTransaction(serialNumber: 35, date: "23.09.2026", title: "MANDA HARS", remarks: "UPI/MANDA HARS/XX35-3@ibl/Payment fr/ICICI Bank/061037014511/IBL8ed0a8d7474a41809c094a01e9636181", amount: 1660.00, balanceAfter: 2125.20),
        BankTransaction(serialNumber: 34, date: "23.09.2026", title: "SHAIK NAGU", remarks: "UPI/SHAIK NAGU/XX0254@axl/Payment fr/State Bank/514616040100/AXL3e52cc965d704b7bbd3ce05b3511a01a", amount: 3700.00, balanceAfter: 3804.00),
        BankTransaction(serialNumber: 33, date: "09.09.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/XX7920@ptyes/Sent using/State Bank/314276196099/PTMcd02378436ea4288b8cf909b43b34c33", amount: 15000.00, balanceAfter: 31496.35),
        BankTransaction(serialNumber: 32, date: "09.09.2026", title: "SHIVA MIRA", remarks: "UPI/SHIVA MIRA/XXala1@axl/Payment fr/State Bank/486778850630/AXL02b61f65a56041ba857319fe8ce7063f", amount: 4000.00, balanceAfter: 16759.35),
        BankTransaction(serialNumber: 31, date: "03.09.2026", title: "APPLE MEDI", remarks: "UPI/APPLE MEDI/appleservices./Mandate Re/HDFC BANK/103985197218/HDFD53B1FD187984BE8AAF2BD4F7AD7BEED", amount: 5.00, balanceAfter: 16579.41),
        BankTransaction(serialNumber: 30, date: "02.09.2026", title: "Medibuddy", remarks: "UPI/Medibuddy/Medibuddy.payu/Refund for/AIRTEL PAY/624522142864/APB39cf694dd8fb4ef9b97bae554aa7bda3", amount: 30.00, balanceAfter: 76944.41),
        BankTransaction(serialNumber: 29, date: "02.09.2026", title: "MICRON IND", remarks: "NEFT SALARY/CREATIFY T/creat06690.ibz/UPI Pay/ICICI Bank/110580476420/ICI3d34e6996b6b4eaabd2ce9d2ad2097e5", amount: 73000.00, balanceAfter: 79625.46),
        BankTransaction(serialNumber: 28, date: "02.09.2026", title: "MICRON IND", remarks: "NEFT SALARY/CREATIFY T/creat06690.ibz/UPI Pay/ICICI Bank/110579028137/ICI90c0e74d8e44468eaa9a13951de33895", amount: 95000.00, balanceAfter: 101649.06),
        BankTransaction(serialNumber: 27, date: "01.09.2026", title: "VENKATA TRADERS LIMITED", remarks: "VENKATA SERVICES EPF-0001NEFT VISHWATE-00601110003419-HDFC0000240", amount: 1800.00, balanceAfter: 7636.56),
        BankTransaction(serialNumber: 26, date: "31.08.2026", title: "VENKATA TRADERS LIMITED", remarks: "NEFT-CITIN26722839237-TATA CONSULTANCY SERVICES LIMITED-02743853 SALARY AUG-0004794451-CITI0100000", amount: 7002.00, balanceAfter: 7005.96),
        BankTransaction(serialNumber: 25, date: "30.08.2026", title: "PADMA MAND", remarks: "UPI/PADMA MAND/9391257596@ibl/Payment fr/State Bank/291178551998/IBL98f884641f20490c8851dc0e85564839", amount: 10.00, balanceAfter: 153.86),
        BankTransaction(serialNumber: 24, date: "28.08.2026", title: "MEESHO TEC", remarks: "UPI/MEESHO TEC/mtpl1@yesbank/CT22862488/YES BANK L/624071018212/YESB5A1A1E6626752221E06400144FF83E3", amount: 363.00, balanceAfter: 1697.86),
        BankTransaction(serialNumber: 23, date: "24.08.2026", title: "NAVI LIMIT", remarks: "UPI/NAVI LIMIT/navirewards@ic/Upi Fund t/ICICI Bank/110510778474/ICI26082433333333333333333336313866", amount: 6.00, balanceAfter: 5794.32),
        BankTransaction(serialNumber: 22, date: "18.08.2026", title: "APPLE MEDI", remarks: "UPI/APPLE MEDI/appleservices./Mandate Re/HDFC BANK/103875421195/HDF1F0EAEBD13E940508F3E0A6B7439E9C1", amount: 5.00, balanceAfter: 9171.74),
        BankTransaction(serialNumber: 21, date: "17.08.2026", title: "INNOVATIVE", remarks: "UPI/INNOVATIVE/cf.innovativer/UPI Refund/HDFC BANK/103871426918/HDF3050B72C53044F82B031185675868102", amount: 207.00, balanceAfter: 9980.74),
        BankTransaction(serialNumber: 20, date: "07.08.2026", title: "Swiggy Lim", remarks: "UPI/Swiggy Lim/swiggy.refunds/OrderCance/AXIS BANK/843317872196/AXBce2ededfa73e41ba98afcd287604232a", amount: 272.00, balanceAfter: 16887.09),
        BankTransaction(serialNumber: 19, date: "06.08.2026", title: "VENKATA TRADERS LIMITED", remarks: "NEFT-DEUTH00621811047-VENKATA SERVICES LIMITED-600006492445-0660407001-DEUT0784BBY", amount: 14900.00, balanceAfter: 17352.79),
        BankTransaction(serialNumber: 18, date: "05.08.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/vishwaperduem1/Payment fr/FEDERAL BA/359700154503/IBL28cecfa7a53d48f49b16b045643c0572", amount: 100.00, balanceAfter: 3545.79),
        BankTransaction(serialNumber: 17, date: "05.08.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/vishwaperduem1/Payment fr/FEDERAL BA/724166157819/IBL2b14d3544f8946eb9a4c539f5258ba50", amount: 100.00, balanceAfter: 3540.79),
        BankTransaction(serialNumber: 16, date: "04.08.2026", title: "NAVI LIMIT", remarks: "UPI/NAVI LIMIT/navilimited@id/NAVI LIMIT/IDFC FIRST/621676587956/IDFRPTLfdryqGe21c4gnbmhDPPEdAExLsm3", amount: 10.00, balanceAfter: 5265.79),
        BankTransaction(serialNumber: 15, date: "31.07.2026", title: "VENKATA TRADERS LIMITED", remarks: "NEFT-CITIN26707741244-VENKATA SERVICES LIMITED-02743853 SALARY JUL-0004794451-CITI0100000", amount: 17434.00, balanceAfter: 18705.07),
        BankTransaction(serialNumber: 14, date: "29.07.2026", title: "TATA CONSULTANCY SERVICES EPF", remarks: "NEFT-HDFCH01154528648-TATA CONSULTANCY SERVICES EPF-0001NEFT VISHWATE-00601110003419-HDFC0000240", amount: 1848.00, balanceAfter: 3008.67),
        BankTransaction(serialNumber: 13, date: "20.07.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/9949397920@pty/Sent using/State Bank/211235131389/PTM1dea7a75dc854a788304b8550ca463b1", amount: 3500.00, balanceAfter: 10410.36),
        BankTransaction(serialNumber: 12, date: "19.07.2026", title: "MANDA HARS", remarks: "UPI/MANDA HARS/7989508635-2@a/Payment fr/Kotak Mahi/978470029705/AXL9dd808e302df45c4b2bf34301a014b1e", amount: 3500.00, balanceAfter: 6990.36),
        BankTransaction(serialNumber: 11, date: "19.07.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/9949397920@pty/Sent using/State Bank/310693286207/PTM0e12119889f441f9b835fb238e1c4afb", amount: 920.00, balanceAfter: 8056.36),
        BankTransaction(serialNumber: 10, date: "13.07.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/9949397920@pta/Sent using/CANARA BAN/619436805190/PTM2a9ef18ebcd0419f9b42e29704cd48e2", amount: 600.00, balanceAfter: 9161.31),
        BankTransaction(serialNumber: 9, date: "12.07.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/9949397920@pta/Sent using/CANARA BAN/619335061459/PTM37f9bdb011144b6c9d4b10b559e10a50", amount: 600.00, balanceAfter: 9464.36),
        BankTransaction(serialNumber: 8, date: "09.07.2026", title: "UBER INDIA", remarks: "UPI/UBER INDIA/uber1.rzp@hdfc/Refund for/HDFC BANK/103640746932/HDF08BEEC7B163943929114F9914C4FDCA6", amount: 1.00, balanceAfter: 10327.64),
        BankTransaction(serialNumber: 7, date: "30.06.2026", title: "VENKATA TRADERS LIMITED", remarks: "NEFT-CITIN26691976842-VENKATA SERVICES LIMITED-02743853 SALARY JUN-0004794451-CITI0100000", amount: 24602.00, balanceAfter: 24963.96),
        BankTransaction(serialNumber: 6, date: "30.06.2026", title: "Credit trxn", remarks: "004001665644:Int.Pd:30-03-2026 to 29-06-2026", amount: 58.00, balanceAfter: 361.96),
        BankTransaction(serialNumber: 5, date: "29.06.2026", title: "Mr Kanduku", remarks: "UPI/Mr Kanduku/8341510077@pta/Sent using/INDIAN BAN/618026506904/PTMbcfb247b165945478f04659bdaa2cdb5", amount: 200.00, balanceAfter: 303.96),
        BankTransaction(serialNumber: 4, date: "29.06.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/9949397920@pty/Sent using/CANARA BAN/309424148864/PTM7ea7fbb6a7044eb5a7aa83eec0ccb6aa", amount: 1000.00, balanceAfter: 1203.96),
        BankTransaction(serialNumber: 3, date: "27.06.2026", title: "MANDA VISH", remarks: "UPI/MANDA VISH/9949397920@ybl/Payment fr/CANARA BAN/883009146889/YBLbf018361c49540f6af7b8ef53038197e", amount: 3600.00, balanceAfter: 3746.96),
        BankTransaction(serialNumber: 2, date: "17.06.2026", title: "VENKATA TRADERS LIMITED", remarks: "NEFT-DEUTH00616836738-VENKATA SERVICES LIMITED-600006422487-0660407001-DEUT0784BBY", amount: 8968.00, balanceAfter: 9346.65),
        BankTransaction(serialNumber: 1, date: "10.06.2026", title: "APPLE MEDI", remarks: "UPI/APPLE MEDI/appleservices./Mandate Re/HDFC BANK/103461484819/HDF1B946389537C4D4EBFB5A4842E387AE8", amount: 389.00, balanceAfter: 3936.08)
    ]
}
