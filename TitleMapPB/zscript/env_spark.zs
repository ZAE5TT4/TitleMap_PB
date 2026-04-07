class EnvSpark : Actor
{
    int m_Life;
    double m_RollSpeed;

    default
    {
        Radius 4;
        Height 4;
        Scale 0.3;
        RenderStyle "Add";
        Alpha 1.0;
        Gravity 0.30;

        +BRIGHT
        +NOBLOCKMAP
        +NOINTERACTION
        +FORCEYBILLBOARD   // лучше для искр, чем XY
        +ROLLSPRITE
        Damage 0;
    }

    override void PostBeginPlay()
    {
        Super.PostBeginPlay();

        // случайный размер ВОКРУГ базового 0.2
        double s = 0.3 * frandom(0.7, 1.6);
        Scale = (s, s);

        vector3 dir = (frandom(-1.0, 1.0), frandom(-1.0, 1.0), frandom(-1.0, 1.0));
        if (dir.Length() < 0.001)
            dir = (0, 0, 1);

        dir = dir.Unit();

        double speed = frandom(6.0, 14.0);
        Vel = dir * speed;

        m_Life = random(40, 50);

        // вращение влево/вправо
        Roll = frandom(0.0, 360.0);
        m_RollSpeed = frandom(-20.0, 20.0);
    }

    override void Tick()
    {
        Super.Tick();

        m_Life--;
        if (m_Life <= 0)
        {
            Destroy();
            return;
        }

        Alpha = double(m_Life) / 30.0;

        // шум только по XY, чтобы искры не "взлетали" повторно
        Vel = (
            Vel.X * 0.96 + frandom(-0.20, 0.20),
            Vel.Y * 0.96 + frandom(-0.20, 0.20),
            Vel.Z * 0.90 + frandom(-0.03, 0.01)
        );

        Roll += m_RollSpeed;
    }

    States
    {
    Spawn:
        PBSH A 1;
        Loop;
    }
}

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

class EnvFireLineSpark : Actor
{
    int m_Life;
    int m_MaxLife;

    double m_BaseScale;

    double m_RollVel;
    double m_RollWaveSpeed;
    double m_RollWaveAmp;
    double m_RollPhase;

    double m_DriftX;
    double m_DriftY;

    default
    {
        Radius 8;
        Height 8;
        Scale 0.34;
        RenderStyle "Add";
        Alpha 1.0;
        Gravity 0.018;

        +BRIGHT
        +NOBLOCKMAP
        +NOINTERACTION
        +NOCLIP
        +ROLLSPRITE
        +FORCEYBILLBOARD

        Damage 0;
    }

    override void PostBeginPlay()
    {
        Super.PostBeginPlay();

        // Частицы меньше
        m_BaseScale = 0.34 * frandom(0.80, 1.20);
        Scale = (m_BaseScale, m_BaseScale);

        // Живут чуть дольше, чтобы не было ощущения резкого обрыва
        m_MaxLife = random(110, 170);
        m_Life = m_MaxLife;

        // Нормальное натуральное вращение
        Roll = frandom(-20.0, 20.0);
        m_RollVel = frandom(-2.2, 2.2);          // основное вращение
        m_RollWaveSpeed = frandom(0.06, 0.14);   // скорость покачивания
        m_RollWaveAmp = frandom(0.6, 1.4);       // амплитуда покачивания
        m_RollPhase = frandom(0.0, 6.28318);

        // Разлёт: сильно вверх, но и заметно в стороны
        vector3 dir = (
            frandom(-5.5, 5.5),
            frandom(-4.6, 4.6),
            frandom(3.0, 6.4)
        );

        if (dir.Length() < 0.001)
            dir = (0, 0, 1);

        dir = dir.Unit();

        double speed = frandom(5.5, 9.5);
        Vel = dir * speed;

        m_DriftX = frandom(-0.020, 0.020);
        m_DriftY = frandom(-0.018, 0.018);

        // Рандомный выбор спрайта
        int spr = random(0, 13);

        switch (spr)
        {
            case 0:  SetStateLabel("SparkA"); break;
            case 1:  SetStateLabel("SparkB"); break;
            case 2:  SetStateLabel("SparkC"); break;
            case 3:  SetStateLabel("SparkD"); break;
            case 4:  SetStateLabel("SparkE"); break;
            case 5:  SetStateLabel("SparkF"); break;
            case 6:  SetStateLabel("SparkG"); break;
            case 7:  SetStateLabel("SparkH"); break;
            case 8:  SetStateLabel("SparkI"); break;
            case 9:  SetStateLabel("SparkJ"); break;
            case 10: SetStateLabel("SparkK"); break;
            case 11: SetStateLabel("SparkL"); break;
            case 12: SetStateLabel("SparkM"); break;
            default: SetStateLabel("SparkN"); break;
        }
    }

    override void Tick()
    {
        Super.Tick();

        if (--m_Life <= 0)
        {
            Destroy();
            return;
        }

        double age = double(m_MaxLife - m_Life);
        double k = double(m_Life) / double(m_MaxLife); // 1.0 -> 0.0

        // Плавное исчезновение БЕЗ резкого обрыва в конце
        Alpha = 0.01 + 0.99 * k;

        // Лёгкое уменьшение к концу жизни
        double s = m_BaseScale * (0.88 + 0.12 * k);
        Scale = (s, s);

        // Натуральное вращение:
        // постоянная медленная угловая скорость + лёгкое живое покачивание
        Roll += m_RollVel + sin(age * m_RollWaveSpeed + m_RollPhase) * m_RollWaveAmp * k;

        // Очень плавно замедляем вращение
        m_RollVel *= 0.994;

        // Движение
        Vel.X = Vel.X * 0.992 + frandom(-0.028, 0.028) + m_DriftX;
        Vel.Y = Vel.Y * 0.991 + frandom(-0.024, 0.024) + m_DriftY;
        Vel.Z = Vel.Z * 0.996 + frandom(0.010, 0.036);

        if (Vel.Z < 0.20)
            Vel.Z = 0.20;
    }

    States
    {
    Spawn:
        PBSH B 1;
        Loop;

    SparkA:
        ISKR A 1 Bright;
        Loop;

    SparkB:
        ISKR B 1 Bright;
        Loop;

    SparkC:
        ISKR C 1 Bright;
        Loop;

    SparkD:
        ISKR D 1 Bright;
        Loop;

    SparkE:
        ISKR E 1 Bright;
        Loop;

    SparkF:
        ISKR F 1 Bright;
        Loop;

    SparkG:
        ISKR G 1 Bright;
        Loop;

    SparkH:
        ISKR H 1 Bright;
        Loop;

    SparkI:
        ISKR I 1 Bright;
        Loop;

    SparkJ:
        ISKR J 1 Bright;
        Loop;

    SparkK:
        ISKR K 1 Bright;
        Loop;

    SparkL:
        ISKR L 1 Bright;
        Loop;

    SparkM:
        ISKR M 1 Bright;
        Loop;

    SparkN:
        ISKR N 1 Bright;
        Loop;
    }
}